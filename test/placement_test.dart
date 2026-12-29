import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/backup/backup.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/screens/home_screen.dart';
import 'package:moji/screens/placement_screen.dart';
import 'package:moji/screens/welcome_screen.dart';

import 'test_helpers.dart';

void main() {
  test('Recommendations prioritize reading and only use available paths', () {
    final courses = readAllCourses();
    for (final lang in ['ja', 'zh']) {
      for (final path in startingPaths(lang).keys) {
        expect(courses.where((c) => c.id == '${lang}_${path}_course'), hasLength(1));
      }
      expect(suggestedPath(lang, 0, 0), lang == 'ja' ? 'hiragana' : 'pinyin');
      expect(suggestedPath(lang, 1, 2), lang == 'ja' ? 'hiragana' : 'pinyin');
      expect(suggestedPath(lang, 2, 1), 'speaking');
      expect(suggestedPath(lang, 2, 2), 'sentences');
    }
  });

  for (final size in [const Size(360, 740), const Size(1280, 850)]) {
    testWidgets('Welcome offers optional Mandarin placement at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = MemoryStore();
      final app = AppState(store: store, speaker: SilentSpeaker())..courses = readAllCourses();
      bool done = false;
      await tester.pumpWidget(MaterialApp(home: WelcomeScreen(app: app, onDone: () => done = true)));
      Future<void> tap(String label) async {
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await tap('Mandarin');
      await tap('Find a starting point');
      await tap('Skip');
      expect(store.stats.lastCourse, isNull);
      await tap('Find a starting point');
      for (var i = 0; i < 4; i++) {
        await tap('Not sure');
      }
      expect(find.text('Try Pinyin'), findsOneWidget);
      await tap('Try again');
      for (final answer in ['pā', 'd', '再见', '多少钱']) {
        await tap(answer);
      }
      expect(find.text('Try Everyday sentences'), findsOneWidget);
      await tap('Pinyin');
      await tap('Use this path');
      expect(store.stats.lastCourse, isNull);
      await tap('Japanese');
      expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'First phrases')).selected, isTrue);
      await tap('Mandarin');
      await tap('See my learning path');
      expect(done, isTrue);
      expect(store.stats.lastCourse, 'zh_pinyin_course');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Profile resumes existing lessons and preserves both languages at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = MemoryStore();
      final app = AppState(store: store, speaker: SilentSpeaker())
        ..courses = readAllCourses()
        ..decks = readAllDecks()
        ..stats = Stats.fromJson({'course': 'zh_pinyin_course', 'xp': 55, 'goal': 50,
            'bookmarks': ['ja_kanji:1']});
      final course = app.courses.firstWhere((c) => c.id == 'ja_sentences_course');
      final key = course.keyFor(course.units.first);
      app.completedUnits = {key};
      await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      final link = find.text('Find a starting point');
      await tester.scrollUntilVisible(link, 160, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      for (final answer in ['き', 'shi', 'おはよう', 'ありがとう']) {
        await tester.tap(find.text(answer));
        await tester.pumpAndSettle();
      }
      expect(find.text('Reading 2/2 · Phrases 2/2'), findsOneWidget);
      await tester.tap(find.text('Use this path'));
      await tester.pumpAndSettle();
      expect(store.stats.lastCourse, course.id);
      expect(app.nextUnit('ja')!.index, 1);
      expect(app.nextUnit('ja')!.course.id, course.id);
      expect(app.nextUnit('zh')!.course.id, 'zh_pinyin_course');
      final backup = BackupData.decode(app.snapshot().encode(DateTime.now()));
      expect(backup.units, {key});
      expect(backup.stats.courseFor('zh'), 'zh_pinyin_course');
      expect(backup.stats.courseFor('ja'), course.id);
      expect(backup.stats.xp, 55);
      expect(backup.stats.goal, 50);
      expect(backup.stats.bookmarks, {'ja_kanji:1'});
      expect(tester.takeException(), isNull);
    });
  }
}
