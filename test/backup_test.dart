import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/backup/backup.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/platform/file_transfer.dart';
import 'package:moji/platform/install_service.dart';
import 'package:moji/screens/settings_screen.dart';
import 'package:moji/srs/scheduler.dart';

import 'test_helpers.dart';

final DateTime now = DateTime(2026, 12, 7, 9);

AppState appWith({int xp = 250, int streak = 4, Set<String> units = const {'a', 'b'}, int cards = 3, MemoryStore? store}) {
  final app = AppState(store: store ?? MemoryStore(), speaker: SilentSpeaker());
  app.progress = {
    for (var i = 0; i < cards; i++)
      'deck:$i': CardState(reps: i + 1, lapses: 0, ease: 2.5, intervalDays: i + 2, dueMs: 1000 * i),
  };
  app.completedUnits = {...units};
  app.stats = Stats(xp: xp, streak: streak, bestStreak: streak, goal: 50, freezes: 1, history: const {'2026-12-06': 40});
  return app;
}

class FakeFiles implements FileTransfer {
  FakeFiles({this.supported = true});
  @override
  final bool supported;
  String? savedName;
  String? savedText;
  String? toPick;
  bool failSave = false;
  @override
  Future<void> save(String name, String text) async {
    if (failSave) throw StateError('blocked');
    savedName = name;
    savedText = text;
  }

  @override
  Future<String?> pick() async => toPick;
}

class FakeInstall extends ChangeNotifier implements InstallService {
  FakeInstall({this.installed = false, this.canPrompt = false, this.needsManualSteps = false});
  @override
  bool installed;
  @override
  bool canPrompt;
  @override
  bool needsManualSteps;
  bool accept = true;
  int prompts = 0;
  @override
  Future<bool> prompt() async {
    prompts++;
    if (accept) {
      installed = true;
      notifyListeners();
    }
    return accept;
  }
}

class FakeLog implements BackupLog {
  DateTime? at;
  @override
  Future<DateTime?> lastBackup() async => at;
  @override
  Future<void> markBackedUp(DateTime when) async => at = when;
}

void main() {
  group('BackupData', () {
    test('round-trips everything that is the learner\'s own', () {
      final text = appWith().snapshot().encode(now);
      final back = BackupData.decode(text);
      expect(back.units, {'a', 'b'});
      expect(back.cards, 3);
      expect(back.progress['deck:2']!.intervalDays, 4);
      expect(back.stats.xp, 250);
      expect(back.stats.goal, 50);
      expect(back.stats.freezes, 1);
      expect(back.stats.history['2026-12-06'], 40);
      expect(back.exportedAt, isNotNull);
      expect(back.summary, 'level 3, 250 XP, 2 lessons, 3 flashcards, 4-day streak');
      expect(BackupData.fileName(now), 'moji-backup-2026-12-07.json');
    });

    test('says what is wrong and never throws anything else', () {
      void bad(String text, String fragment) {
        expect(
          () => BackupData.decode(text),
          throwsA(isA<BackupException>().having((e) => e.message, 'message', contains(fragment))),
        );
      }

      bad('hello', 'not readable');
      bad('[1,2]', 'not a Moji backup');
      bad('{"kind":"other","version":1}', 'not a Moji backup');
      bad('{"kind":"moji-backup"}', 'version');
      bad('{"kind":"moji-backup","version":2,"progress":{},"units":[],"stats":{}}', 'newer version');
      bad('{"kind":"moji-backup","version":1,"progress":{"x":5},"units":[],"stats":{}}', 'damaged');
      bad('{"kind":"moji-backup","version":1,"progress":{},"units":"no","stats":{}}', 'damaged');
      bad('{"kind":"moji-backup","version":1,"progress":{},"units":[],"stats":null}', 'damaged');
    });

    test('an empty backup is recognised', () {
      final empty = BackupData.decode(appWith(xp: 0, streak: 0, units: {}, cards: 0).snapshot().encode(now));
      expect(empty.isEmpty, isTrue);
    });
  });

  group('AppState.restore', () {
    test('replaces progress, saves it, and hands back what it replaced', () async {
      final store = MemoryStore();
      final app = appWith(xp: 40, units: {'x'}, cards: 1, store: store);
      final backup = appWith(xp: 900, units: {'a', 'b', 'c'}, cards: 5).snapshot();
      var heard = 0;
      app.addListener(() => heard++);
      final before = await app.restore(backup);
      expect(app.stats.xp, 900);
      expect(app.completedUnits, {'a', 'b', 'c'});
      expect(app.progress.length, 5);
      expect(store.stats.xp, 900);
      expect(store.units, {'a', 'b', 'c'});
      expect(store.cards.length, 5);
      expect(heard, 1);
      expect(before.stats.xp, 40);
      await app.restore(before);
      expect(app.stats.xp, 40);
      expect(store.units, {'x'});
    });
  });

  group('SettingsScreen', () {
    Future<void> pumpScreen(WidgetTester tester, AppState app,
        {FakeFiles? files, FakeInstall? install, FakeLog? log}) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: SettingsScreen(
          app: app,
          files: files ?? FakeFiles(),
          install: install ?? FakeInstall(),
          log: log ?? FakeLog(),
          clock: () => now,
        ),
      ));
      await tester.pump();
    }

    testWidgets('saves a backup file and remembers when', (tester) async {
      final files = FakeFiles();
      final log = FakeLog();
      await pumpScreen(tester, appWith(), files: files, log: log);
      expect(find.text('No backup made yet.'), findsOneWidget);
      await tester.tap(find.text('Save backup file'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(files.savedName, 'moji-backup-2026-12-07.json');
      expect(jsonDecode(files.savedText!)['kind'], 'moji-backup');
      expect(find.text('Last backup: 2026-12-07.'), findsOneWidget);
      expect(log.at, now);
    });

    testWidgets('a browser that blocks the download gets a way out, and no false "saved"', (tester) async {
      final files = FakeFiles()..failSave = true;
      final log = FakeLog();
      await pumpScreen(tester, appWith(), files: files, log: log);
      await tester.tap(find.text('Save backup file'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Copy backup text instead'), findsOneWidget);
      expect(log.at, isNull);
    });

    testWidgets('without file support only copy and paste are offered', (tester) async {
      await pumpScreen(tester, appWith(), files: FakeFiles(supported: false));
      expect(find.text('Save backup file'), findsNothing);
      expect(find.text('Restore from file'), findsNothing);
      expect(find.text('Copy backup text'), findsOneWidget);
      expect(find.text('Paste backup text'), findsOneWidget);
    });

    testWidgets('restore asks first, shows both sides, replaces, and can be undone', (tester) async {
      final app = appWith(xp: 40, units: {'x'}, cards: 1);
      final backupText = appWith(xp: 900, units: {'a', 'b', 'c'}, cards: 5).snapshot().encode(now);
      final files = FakeFiles()..toPick = backupText;
      await pumpScreen(tester, app, files: files);
      await tester.tap(find.text('Restore from file'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Replace progress on this device?'), findsOneWidget);
      expect(find.textContaining('level 1, 40 XP'), findsOneWidget);
      expect(find.textContaining('level 10, 900 XP, 3 lessons, 5 flashcards'), findsOneWidget);
      expect(app.stats.xp, 40, reason: 'nothing changes before the learner agrees');

      await tester.tap(find.text('Replace'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 1)); // the snackbar slides in
      expect(app.stats.xp, 900);
      expect(find.textContaining('Restored'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(app.stats.xp, 40);
      expect(app.completedUnits, {'x'});
    });

    testWidgets('cancelling the confirmation changes nothing', (tester) async {
      final app = appWith(xp: 40);
      final files = FakeFiles()..toPick = appWith(xp: 900).snapshot().encode(now);
      await pumpScreen(tester, app, files: files);
      await tester.tap(find.text('Restore from file'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(app.stats.xp, 40);
    });

    testWidgets('a bad file is explained and nothing changes', (tester) async {
      final app = appWith(xp: 40);
      final files = FakeFiles()..toPick = '{"hello": 1}';
      await pumpScreen(tester, app, files: files);
      await tester.tap(find.text('Restore from file'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('That is not a Moji backup file.'), findsOneWidget);
      expect(app.stats.xp, 40);
    });

    testWidgets('pasted text restores too, and cancelling the file picker does nothing', (tester) async {
      final app = appWith(xp: 40);
      final files = FakeFiles()..toPick = null;
      await pumpScreen(tester, app, files: files);
      await tester.tap(find.text('Restore from file'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Replace progress on this device?'), findsNothing);

      await tester.tap(find.text('Paste backup text'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(find.byType(TextField), appWith(xp: 700).snapshot().encode(now));
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Replace'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(app.stats.xp, 700);
    });

    testWidgets('install card matches what the browser can do', (tester) async {
      await pumpScreen(tester, appWith(), install: FakeInstall(installed: true));
      expect(find.textContaining('is installed on this device'), findsOneWidget);

      final prompt = FakeInstall(canPrompt: true);
      await pumpScreen(tester, appWith(), install: prompt);
      await tester.tap(find.text('Install app'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(prompt.prompts, 1);
      expect(find.textContaining('is installed on this device'), findsOneWidget);

      await pumpScreen(tester, appWith(), install: FakeInstall(needsManualSteps: true));
      expect(find.textContaining('Add to Home Screen'), findsOneWidget);
      expect(find.text('Install app'), findsNothing);

      await pumpScreen(tester, appWith(), install: FakeInstall());
      expect(find.textContaining('browser\'s menu'), findsOneWidget);
    });

    testWidgets('declining the install prompt says it can be done later', (tester) async {
      final install = FakeInstall(canPrompt: true)..accept = false;
      await pumpScreen(tester, appWith(), install: install);
      await tester.tap(find.text('Install app'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('from your browser\'s menu'), findsOneWidget);
    });
  });
}
