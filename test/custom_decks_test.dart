import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moji/app_state.dart';
import 'package:moji/backup/backup.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/models/custom_deck.dart';
import 'package:moji/screens/home_screen.dart';
import 'package:moji/services/progress_store.dart';

import 'test_helpers.dart';

class _FailingStore extends MemoryStore {
  @override
  Future<void> saveStats(Stats value) async => throw StateError('Unavailable');
}

void main() {
  test('Legacy backup, failed save and empty decks', () async {
    final app = AppState(store: _FailingStore(), speaker: SilentSpeaker());
    final before = app.snapshot().encode(DateTime.now()).replaceFirst('"customDecks": [],', '');
    expect(BackupData.decode(before).stats.customDecks, isEmpty);
    final empty = CustomDeck('ja', 'Trip', []);
    await expectLater(app.changeDeck(null, empty), throwsStateError);
    expect(app.stats.customDecks, isEmpty);
    app.stats = Stats(customDecks: [empty]);
    expect(app.snapshot().isEmpty, isFalse);
    expect(app.stats.earn(3, DateTime.now()).customDecks.single.name, 'Trip');
    expect(CustomDeck.nameError(' trip ', 'ja', [empty]), isNotNull);
    expect(CustomDeck.nameError('   ', 'ja', []), isNotNull);
  });

  for (final size in [const Size(360, 740), const Size(1280, 850)]) {
    testWidgets('Custom decks persist and stay separate at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = SharedPrefsProgressStore();
      final zh = readAllDecks().firstWhere((d) => d.lang == 'zh' && d.cards.isNotEmpty);
      final other = zh.keyFor(zh.cards.first);
      await store.saveStats(Stats(xp: 17, bookmarks: {'ja_kanji:1', other}));
      Future<void> tap(Finder target) async {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<AppState> launch() async {
        final app = AppState(store: SharedPrefsProgressStore(), speaker: SilentSpeaker())
          ..courses = readAllCourses()
          ..decks = readAllDecks();
        app.stats = await app.store.loadStats();
        await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
        await tap(find.text('Explore'));
        await tap(find.text('Dictionary'));
        await tap(find.text('Saved'));
        await tap(find.text('My decks'));
        return app;
      }

      Future<void> nameDeck(String name, {bool rename = false}) async {
        await tap(rename ? find.byTooltip('Rename deck') : find.text('New deck'));
        await tester.enterText(find.byType(TextFormField), name);
        await tap(find.text(rename ? 'Rename' : 'Create'));
      }

      final first = await launch();
      await nameDeck(' Trip ');
      await tap(find.byType(CheckboxListTile));
      await nameDeck('Travel', rename: true);
      expect(first.stats.customDecks.single.keys, {'ja_kanji:1'});
      await expectLater(first.changeDeck(null, CustomDeck('ja', 'Wrong', [other])),
          throwsArgumentError);
      await nameDeck('Numbers');
      expect(find.text('Review deck (0)'), findsOneWidget);
      await tap(find.text('Numbers'));
      await tap(find.text('Travel').last);
      await tap(find.text('Review deck (1)'));
      await tap(find.text('Reveal'));
      expect(find.text('ichi'), findsOneWidget);
      await tap(find.text('Finish'));
      await tester.pumpWidget(const SizedBox.shrink());
      final app = await launch();
      expect(find.text('Travel'), findsOneWidget);
      expect(find.text('Review deck (1)'), findsOneWidget);
      await tap(find.byType(CheckboxListTile));
      expect(find.text('Review deck (0)'), findsOneWidget);
      expect(app.stats.bookmarks, {'ja_kanji:1', other});
      await tap(find.byType(CheckboxListTile));
      for (var i = 0; i < 2; i++) {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      await tap(find.text('中文'));
      await tap(find.text('Dictionary'));
      await tap(find.text('Saved'));
      await tap(find.text('My decks'));
      expect(find.text('Travel'), findsNothing);
      await nameDeck('Travel');
      await tap(find.byType(CheckboxListTile));
      expect(app.stats.customDecks.last.keys, {other});
      final backup = BackupData.decode(app.snapshot().encode(DateTime.now()));
      await tap(find.byTooltip('Delete deck'));
      await tap(find.text('Cancel'));
      expect(app.stats.customDecks, hasLength(3));
      await tap(find.byTooltip('Delete deck'));
      await tap(find.text('Delete'));
      expect((await store.loadStats()).customDecks.map((d) => d.lang), ['ja', 'ja']);
      expect(app.stats.bookmarks, {'ja_kanji:1', other});
      await app.restore(backup);
      expect((await store.loadStats()).customDecks.last.keys, {other});
      await app.toggleBookmark(zh, zh.cards.first);
      expect(app.stats.customDecks.last.keys, isEmpty);
      expect(app.stats.customDecks.first.keys, {'ja_kanji:1'});
      expect(app.stats.xp, 17);
      expect(tester.takeException(), isNull);
    });
  }
}
