import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/models/story.dart';
import 'package:moji/screens/home_screen.dart';
import 'package:moji/screens/recap_screen.dart';
import 'package:moji/screens/story_screen.dart';
import 'package:moji/services/story_loader.dart';

import 'test_helpers.dart';

// Run from the project root: flutter test

Story _story(String lang) => parseStory(File('assets/story/$lang.json').readAsStringSync());

AppState _app() {
  final app = AppState(store: MemoryStore(), speaker: SilentSpeaker());
  app.courses = readAllCourses();
  app.decks = readAllDecks();
  app.stories = [for (final l in storyFiles) _story(l)];
  return app;
}

void _finishLessons(AppState app, String lang, int n) {
  var left = n;
  for (final course in app.courses.where((c) => c.lang == lang)) {
    for (final unit in course.units) {
      if (left-- > 0) app.completedUnits.add(course.keyFor(unit));
    }
  }
}

void main() {
  group('story content', () {
    for (final lang in storyFiles) {
      test('$lang: chapters open in order, and all of them can be opened', () {
        final story = _story(lang);
        final courses = readAllCourses().where((c) => c.lang == lang);
        final total = courses.fold<int>(0, (a, c) => a + c.units.length);
        var last = 0;
        for (final chapter in story.chapters) {
          expect(chapter.unlockAt, greaterThan(last), reason: chapter.title);
          expect(chapter.unlockAt, lessThanOrEqualTo(total));
          expect(chapter.scene, isNotEmpty);
          expect(chapter.lines.length, inInclusiveRange(4, 7));
          last = chapter.unlockAt;
        }
        expect(story.chapters.length, 8);
      });

      test('$lang: every line is a lesson sentence with a recorded clip', () {
        final story = _story(lang);
        final fronts = <String, String>{};
        for (final course in readAllCourses().where((c) => c.lang == lang)) {
          for (final unit in course.units) {
            for (final item in unit.items) {
              fronts[item.front] = item.reading;
            }
          }
        }
        final clips = ((jsonDecode(File('assets/audio/manifest.json').readAsStringSync())
                as Map<String, dynamic>)['clips'] as Map<String, dynamic>)[lang] as Map<String, dynamic>;
        for (final chapter in story.chapters) {
          for (final line in chapter.lines) {
            expect(fronts[line.native], line.reading, reason: 'not a lesson item: ${line.native}');
            expect(clips.containsKey(line.native), isTrue, reason: 'no clip for ${line.native}');
            expect(line.meaning, isNotEmpty);
          }
        }
      });
    }

    test('chapters open as lessons are finished', () {
      final story = _story('ja');
      expect(story.openCount(0), 0);
      expect(story.openCount(story.chapters.first.unlockAt), 1);
      expect(story.nextClosed(0), same(story.chapters.first));
      expect(story.openCount(1000), story.chapters.length);
      expect(story.nextClosed(1000), isNull);
    });

    test('lessons finished are counted per language', () {
      final app = _app();
      _finishLessons(app, 'ja', 5);
      expect(app.lessonsDone('ja'), 5);
      expect(app.lessonsDone('zh'), 0);
    });
  });

  group('story screens', () {
    testWidgets('home shows the story card for the chosen language and opens the chapter list', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final app = _app();
      await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
      await tester.pump();
      expect(find.text('Story: A week in Tokyo'), findsOneWidget);
      expect(find.textContaining('Finish 3 more lessons to open chapter 1'), findsOneWidget);

      await tester.tap(find.text('中文'));
      await tester.pump();
      expect(find.text('Story: A week in Beijing'), findsOneWidget);

      await tester.tap(find.text('Story: A week in Beijing'));
      await tester.pumpAndSettle();
      expect(find.text('1. Landing'), findsOneWidget);
      expect(find.textContaining('Finish 3 more lessons to open this chapter'), findsOneWidget);
    });

    testWidgets('an open chapter shows its lines, and the English can be hidden', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final app = _app();
      _finishLessons(app, 'ja', 3);
      final story = app.storyFor('ja')!;
      await tester.pumpWidget(MaterialApp(home: StoryScreen(app: app, story: story)));
      await tester.pump();
      expect(find.textContaining('1 of 8 chapters open'), findsOneWidget);
      expect(find.textContaining('Finish 5 more lessons'), findsWidgets); // chapter 2 needs 8

      await tester.tap(find.text('1. Landing'));
      await tester.pumpAndSettle();
      expect(find.text('hajimemashite'), findsOneWidget);
      expect(find.text('nice to meet you (first meeting)'), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(find.text('nice to meet you (first meeting)'), findsNothing);
      await tester.tap(find.text('hajimemashite'));
      await tester.pump();
      expect(find.text('nice to meet you (first meeting)'), findsOneWidget);
    });

    testWidgets('the weekly recap shows the week and copies a summary', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final app = _app();
      final now = DateTime(2026, 3, 14, 12);
      app.stats = app.stats.earn(30, DateTime(2026, 3, 12, 10)).earn(40, now);

      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

      await tester.pumpWidget(MaterialApp(home: RecapScreen(app: app, clock: () => now)));
      await tester.pump();
      expect(find.text('70'), findsOneWidget);
      expect(find.text('2 of 7'), findsOneWidget);
      await tester.tap(find.text('Copy my week'));
      await tester.pump();
      expect(copied, startsWith('My week in Moji: 70 XP over 2 of 7 days'));
      expect(find.textContaining('Copied'), findsOneWidget);
    });
  });
}
