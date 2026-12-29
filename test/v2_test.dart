import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/home_screen.dart';
import 'package:moji/screens/lesson_screen.dart';
import 'package:moji/screens/welcome_screen.dart';
import 'package:moji/services/progress_store.dart';
import 'package:moji/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('first run saves language, path and goal and recognizes returning learners', (tester) async {
    SharedPreferences.setMockInitialValues({});
    expect(await SharedPrefsProgressStore.hasSavedStudy(), isFalse);
    final store = SharedPrefsProgressStore();
    final app = AppState(store: store, speaker: SilentSpeaker())..courses = readAllCourses();
    bool done = false;
    await tester.pumpWidget(MaterialApp(home: WelcomeScreen(app: app, onDone: () => done = true)));
    for (final label in ['Mandarin', 'Pinyin', 'Serious · 50 XP', 'See my learning path']) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(done, isTrue);
    expect(await SharedPrefsProgressStore.hasSavedStudy(), isTrue);
    final stats = await store.loadStats();
    expect(stats.lang, 'zh');
    expect(stats.goal, 50);
    expect(app.nextUnit(stats.lang)!.course.id, 'zh_pinyin_course');
    expect(stats.lastCourse, 'zh_pinyin_course');
  });

  testWidgets('phone navigation and roadmap lock feedback', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
      ..courses = readAllCourses()
      ..decks = readAllDecks();
    await tester.pumpWidget(MaterialApp(theme: buildTheme(Brightness.dark), home: HomeScreen(app: app)));
    for (final (label, target) in [
      ('Practice', 'Speaking'),
      ('Explore', 'Phrasebook'),
      ('Review', 'All flashcard decks'),
      ('Profile', 'Your progress'),
      ('Learn', 'Continue')
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      if (label == 'Explore') {
        await tester.scrollUntilVisible(find.text(target), 160,
            scrollable: find.byType(Scrollable).first);
        await tester.pumpAndSettle();
      }
      expect(find.text(target), findsOneWidget);
    }
    final unit = find.text('2. ${app.courses.first.units[1].title}');
    await tester.scrollUntilVisible(unit, 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(unit);
    await tester.pumpAndSettle();
    expect(find.textContaining('to unlock this unit.'), findsOneWidget);
    expect(find.byType(LessonScreen), findsNothing);
  });

  testWidgets('finish a speaking lesson including retries and advance to the next unit', (tester) async {
    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
      ..courses = readAllCourses()
      ..decks = readAllDecks();
    final course = app.courses.first;
    await tester.pumpWidget(MaterialApp(
        theme: buildTheme(Brightness.light), home: LessonScreen(app: app, course: course, unitIndex: 0)));
    Future<void> press(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await press('Start');
    for (final _ in course.units.first.items) {
      await press('Next');
    }
    for (int i = 0; i < 40 && find.text('Continue').evaluate().isNotEmpty; i++) {
      final option = find.descendant(of: find.byType(Card), matching: find.byType(InkWell)).last;
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(find.text('Correct!').evaluate().length + find.text('Not quite.').evaluate().length, 1);
      await press('Continue');
    }
    expect(app.isUnitDone(course, 0), isTrue);
    await press('Start next unit');
    expect(tester.widget<LessonScreen>(find.byType(LessonScreen)).unitIndex, 1);
  });
}
