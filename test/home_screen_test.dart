import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/home_screen.dart';
import 'package:moji/screens/progress_screen.dart';

import 'package:moji/screens/speak_screen.dart';
import 'package:moji/theme/app_theme.dart';

import 'test_helpers.dart';

// Run from the project root: flutter test

AppState _app() {
  final app = AppState(store: MemoryStore(), speaker: SilentSpeaker());
  app.courses = readAllCourses();
  app.decks = readAllDecks();
  return app;
}

Future<void> _pump(WidgetTester tester, Widget screen) async {
  // A tall screen so lazily built list items are on show.
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pump();
}

void main() {
  for (final width in [320.0, 1080.0]) {
    testWidgets('recommended speaking practice follows the language at width $width', (tester) async {
      final app = _app();
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(width < 900 ? Brightness.dark : Brightness.light),
        home: HomeScreen(app: app),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('中文'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Say it aloud'));
      await tester.pumpAndSettle();
      expect(tester.widget<SpeakScreen>(find.byType(SpeakScreen)).course.lang, 'zh');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('home shows the dashboard, language switch, Continue and course sections', (tester) async {
    final app = _app();
    await _pump(tester, HomeScreen(app: app));
    expect(find.text('Moji'), findsOneWidget);
    expect(find.textContaining('Today: 0 / 30 XP'), findsOneWidget);
    expect(find.text('日本語'), findsOneWidget);
    expect(find.text('中文'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Mixed review'), findsOneWidget);
    expect(find.text('Speak'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(find.textContaining('0 of'), findsWidgets);
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.text('All flashcard decks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the language switch changes the courses shown and is remembered', (tester) async {
    final app = _app();
    await _pump(tester, HomeScreen(app: app));
    expect(find.text('Read: hiragana, step by step'), findsOneWidget);
    expect(find.text('Read: tones and hanzi'), findsNothing);

    await tester.tap(find.text('中文'));
    await tester.pump();
    expect(app.stats.lang, 'zh');
    expect(find.text('Read: tones and hanzi'), findsOneWidget);
    expect(find.text('Read: hiragana, step by step'), findsNothing);
  });

  testWidgets('a course opens to show its units, and Continue lists the next unit', (tester) async {
    final app = _app();
    await _pump(tester, HomeScreen(app: app));
    final next = app.nextUnit('ja')!;
    expect(find.textContaining('Unit ${next.index + 1}: ${next.course.units[next.index].title}'), findsOneWidget);
    // The course holding the next unit starts open, so its first unit is listed.
    expect(find.text('1. ${next.course.units.first.title}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping the daily goal lets you change it', (tester) async {
    final app = _app();
    await _pump(tester, HomeScreen(app: app));
    await tester.tap(find.textContaining('Today: 0 / 30 XP'));
    await tester.pumpAndSettle();
    expect(find.text('Daily goal'), findsOneWidget);
    await tester.tap(find.text('Serious: 50 XP a day'));
    await tester.pumpAndSettle();
    expect(app.stats.goal, 50);
    expect(find.textContaining('Today: 0 / 50 XP'), findsOneWidget);
  });

  testWidgets('progress shows totals, the week, cards to work on and badges', (tester) async {
    final app = _app();
    final course = app.courses.firstWhere((c) => c.id == 'ja_hiragana_course');
    await app.completeUnit(course, course.units[0], DateTime.now());
    await _pump(tester, ProgressScreen(app: app));
    expect(find.text('Your progress'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.text('Japanese'), findsOneWidget);
    expect(find.textContaining('Lessons finished: 1 of'), findsOneWidget);
    expect(find.text('Cards to work on'), findsOneWidget);
    expect(find.textContaining('Badges: '), findsOneWidget);
    expect(find.text('First steps'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a badge explains it', (tester) async {
    final app = _app();
    await _pump(tester, ProgressScreen(app: app));
    await tester.tap(find.text('First steps'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Finish your first lesson.'), findsOneWidget);
    expect(find.textContaining('Not earned yet.'), findsOneWidget);
  });
}
