import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/models/badges.dart';
import 'package:moji/models/course.dart';
import 'package:moji/srs/scheduler.dart';

import 'test_helpers.dart';

// Run from the project root: flutter test

void main() {
  late AppState app;
  late MemoryStore store;
  final now = DateTime(2026, 3, 10, 12);

  setUp(() {
    store = MemoryStore();
    app = AppState(store: store, speaker: SilentSpeaker());
    app.courses = readAllCourses();
    app.decks = readAllDecks();
  });

  Course course(String id) => app.courses.firstWhere((c) => c.id == id);

  group('daily goal', () {
    test('finishing a unit can reach the goal once, and reports it once', () async {
      await app.setGoal(20);
      final c = course('ja_hiragana_course');
      await app.completeUnit(c, c.units[0], now);
      expect(app.takeGoalMet(), isTrue);
      expect(app.takeGoalMet(), isFalse);
      await app.completeUnit(c, c.units[1], now);
      expect(app.takeGoalMet(), isFalse, reason: 'the day was already counted');
      expect(app.stats.goalDays, 1);
      expect(store.stats.goal, 20, reason: 'the goal is saved');
    });
  });

  group('badges', () {
    test('the first finished unit earns First steps, once', () async {
      final c = course('ja_hiragana_course');
      await app.completeUnit(c, c.units[0], now);
      final first = app.takeNewBadges();
      expect(first.map((b) => b.id), contains('first_lesson'));
      expect(app.stats.badges, contains('first_lesson'));
      expect(app.takeNewBadges(), isEmpty);
      await app.completeUnit(c, c.units[1], now);
      expect(app.takeNewBadges().map((b) => b.id), isNot(contains('first_lesson')));
    });

    test('finishing every unit of a course earns that course badge', () async {
      final c = course('zh_pinyin_course');
      for (final unit in c.units) {
        await app.completeUnit(c, unit, now);
      }
      final ids = app.takeNewBadges().map((b) => b.id);
      expect(ids, contains('course:zh_pinyin_course'));
      expect(app.stats.badges, contains('course:zh_pinyin_course'));
    });

    test('flashcard reviews and written characters are counted for badges', () async {
      final deck = app.decks.first;
      for (var i = 0; i < 100; i++) {
        await app.grade(deck, deck.cards[i % deck.cards.length], Grade.good, now);
      }
      expect(app.takeNewBadges().map((b) => b.id), contains('reviews_100'));
      for (var i = 0; i < 10; i++) {
        await app.awardXp(AppState.writeXp, now, written: 1);
      }
      expect(app.takeNewBadges().map((b) => b.id), contains('written_10'));
    });

    test('there is a badge per course plus the milestones, with unique ids', () {
      final all = buildBadges(app.courses);
      expect(all.map((b) => b.id).toSet().length, all.length);
      expect(all.where((b) => b.id.startsWith('course:')).length, app.courses.length);
      expect(all.length, greaterThan(app.courses.length + 10));
    });
  });

  group('next unit and summaries', () {
    test('Continue goes to the next unfinished unit of the course last worked on', () async {
      final first = app.nextUnit('ja')!;
      expect(first.index, 0);
      final c = course('ja_katakana_course');
      await app.completeUnit(c, c.units[0], now);
      final next = app.nextUnit('ja')!;
      expect(next.course.id, 'ja_katakana_course');
      expect(next.index, 1);
      expect(app.stats.lastCourse, 'ja_katakana_course');
    });

    test('Continue stays inside the chosen language and is null when everything is done', () async {
      expect(app.nextUnit('zh')!.course.lang, 'zh');
      for (final c in app.courses.where((c) => c.lang == 'zh')) {
        for (final unit in c.units) {
          await app.completeUnit(c, unit, now);
        }
      }
      expect(app.nextUnit('zh'), isNull);
      expect(app.nextUnit('ja'), isNotNull);
    });

    test('summaries count lessons and cards for one language', () async {
      final c = course('zh_basics_course');
      await app.completeUnit(c, c.units[0], now);
      final zh = app.summaryFor('zh', now);
      expect(zh.unitsDone, 1);
      expect(zh.unitsTotal, greaterThan(50));
      expect(zh.cardsLearned, c.units[0].items.length);
      expect(zh.cardsDue, 0);
      expect(app.summaryFor('ja', now).unitsDone, 0);
      expect(app.summaryFor('ja', now).cardsLearned, 0);
    });

    test('well-known cards are those with a gap of three weeks or more', () {
      final deck = app.decks.first;
      app.progress[deck.keyFor(deck.cards[0])] = CardState(
        reps: 6,
        lapses: 0,
        ease: 2.5,
        intervalDays: 30,
        dueMs: now.add(const Duration(days: 30)).millisecondsSinceEpoch,
      );
      app.progress[deck.keyFor(deck.cards[1])] = CardState(
        reps: 1,
        lapses: 0,
        ease: 2.5,
        intervalDays: 3,
        dueMs: now.add(const Duration(days: 3)).millisecondsSinceEpoch,
      );
      final s = app.summaryFor(deck.lang, now);
      expect(s.cardsLearned, 2);
      expect(s.cardsMature, 1);
    });

    test('the weakest cards are those forgotten most, across decks', () {
      final a = app.decks[0];
      final b = app.decks[1];
      CardState lapsed(int lapses) => CardState(
            reps: 0,
            lapses: lapses,
            ease: 1.5,
            intervalDays: 0,
            dueMs: now.millisecondsSinceEpoch,
          );
      app.progress[a.keyFor(a.cards[0])] = lapsed(1);
      app.progress[b.keyFor(b.cards[0])] = lapsed(4);
      app.progress[b.keyFor(b.cards[1])] = lapsed(2);
      final weak = app.weakestCards(limit: 2);
      expect(weak.map((c) => '${c.deck.id}:${c.card.id}'),
          ['${b.id}:${b.cards[0].id}', '${b.id}:${b.cards[1].id}']);
    });

    test('the home language is remembered', () async {
      await app.setLanguage('zh');
      expect(app.stats.lang, 'zh');
      expect(store.stats.lang, 'zh');
    });
  });
}
