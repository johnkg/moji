import 'package:flutter_test/flutter_test.dart';
import 'package:moji/models/stats.dart';

void main() {
  final day1 = DateTime(2026, 3, 10, 9);

  test('first activity starts a streak of one', () {
    final s = const Stats().earn(20, day1);
    expect(s.xp, 20);
    expect(s.currentStreak(day1), 1);
  });

  test('several activities on one day count once', () {
    final s = const Stats().earn(10, day1).earn(10, day1.add(const Duration(hours: 5)));
    expect(s.xp, 20);
    expect(s.currentStreak(day1), 1);
  });

  test('consecutive days extend the streak', () {
    var s = const Stats().earn(5, day1);
    s = s.earn(5, DateTime(2026, 3, 11, 20));
    s = s.earn(5, DateTime(2026, 3, 12, 8));
    expect(s.currentStreak(DateTime(2026, 3, 12, 9)), 3);
  });

  test('streak works across month and year ends', () {
    final s = const Stats().earn(5, DateTime(2025, 12, 31, 23)).earn(5, DateTime(2026, 1, 1, 1));
    expect(s.currentStreak(DateTime(2026, 1, 1, 2)), 2);
  });

  test('a missed day ends the streak and the next activity restarts it', () {
    final s = const Stats().earn(5, day1).earn(5, DateTime(2026, 3, 11, 9));
    final later = DateTime(2026, 3, 14, 9);
    expect(s.currentStreak(later), 0);
    expect(s.earn(5, later).currentStreak(later), 1);
  });

  test('streak is still alive the day after, before studying', () {
    final s = const Stats().earn(5, day1);
    final next = DateTime(2026, 3, 11, 7);
    expect(s.currentStreak(next), 1);
    expect(s.activeToday(next), isFalse);
  });

  test('levels rise every 100 XP and round-trip through json', () {
    final s = const Stats(xp: 250, streak: 2, lastActiveDay: '2026-03-10');
    expect(s.level, 3);
    expect(s.xpIntoLevel, 50);
    final back = Stats.fromJson(s.toJson());
    expect(back.xp, 250);
    expect(back.streak, 2);
    expect(back.lastActiveDay, '2026-03-10');
  });

  goalAndHistoryTests();
}

void goalAndHistoryTests() {
  final monday = DateTime(2026, 3, 9, 9);

  group('daily goal and history', () {
    test('XP today adds up, and starts again the next day', () {
      var s = const Stats().earn(10, monday).earn(5, monday.add(const Duration(hours: 3)));
      expect(s.xpToday(monday), 15);
      final tuesday = monday.add(const Duration(days: 1));
      expect(s.xpToday(tuesday), 0);
      s = s.earn(7, tuesday);
      expect(s.xpToday(tuesday), 7);
    });

    test('the goal counts once a day, when first reached', () {
      var s = const Stats(goal: 30).earn(20, monday);
      expect(s.goalMetToday(monday), isFalse);
      expect(s.goalDays, 0);
      s = s.earn(15, monday);
      expect(s.goalMetToday(monday), isTrue);
      expect(s.goalDays, 1);
      s = s.earn(40, monday); // more XP the same day does not count again
      expect(s.goalDays, 1);
      s = s.earn(30, monday.add(const Duration(days: 1)));
      expect(s.goalDays, 2);
    });

    test('raising the goal after reaching it does not count the day twice', () {
      var s = const Stats(goal: 20).earn(25, monday);
      expect(s.goalDays, 1);
      s = s.copyWith(goal: 50).earn(30, monday);
      expect(s.goalMetToday(monday), isTrue);
      expect(s.goalDays, 1);
    });

    test('the best streak is kept after a streak ends', () {
      var s = const Stats().earn(5, monday);
      s = s.earn(5, monday.add(const Duration(days: 1)));
      s = s.earn(5, monday.add(const Duration(days: 2)));
      expect(s.bestStreak, 3);
      s = s.earn(5, monday.add(const Duration(days: 6)));
      expect(s.currentStreak(monday.add(const Duration(days: 6))), 1);
      expect(s.bestStreak, 3);
    });

    test('lastDays gives seven days ending today with zeros for quiet days', () {
      final s = const Stats().earn(12, monday).earn(8, monday.add(const Duration(days: 2)));
      final days = s.lastDays(7, monday.add(const Duration(days: 2)));
      expect(days.length, 7);
      expect(days.last.value, 8);
      expect(days[days.length - 3].value, 12);
      expect(days.first.value, 0);
      expect(days.first.key.isBefore(days.last.key), isTrue);
    });

    test('only the last 30 days of history are kept', () {
      var s = const Stats();
      for (var i = 0; i < 40; i++) {
        s = s.earn(1, monday.add(Duration(days: i)));
      }
      expect(s.history.length, Stats.historyDays);
      expect(s.history.containsKey(Stats.dayKey(monday)), isFalse);
      expect(s.history.containsKey(Stats.dayKey(monday.add(const Duration(days: 39)))), isTrue);
    });

    test('reviews and written characters are counted', () {
      final s = const Stats().earn(2, monday, reviews: 1).earn(5, monday, written: 1);
      expect(s.reviews, 1);
      expect(s.written, 1);
    });

    test('everything survives json, and old saves load with sensible defaults', () {
      final s = const Stats(goal: 50, lang: 'zh', lastCourse: 'zh_basics_course', badges: {'a', 'b'})
          .earn(60, monday, reviews: 3, written: 2);
      final back = Stats.fromJson(s.toJson());
      expect(back.goal, 50);
      expect(back.lang, 'zh');
      expect(back.lastCourse, 'zh_basics_course');
      expect(back.badges, {'a', 'b'});
      expect(back.goalDays, 1);
      expect(back.reviews, 3);
      expect(back.written, 2);
      expect(back.history, s.history);

      // A save from before goals existed.
      final old = Stats.fromJson({'xp': 250, 'streak': 4, 'last': '2026-03-09'});
      expect(old.xp, 250);
      expect(old.goal, Stats.defaultGoal);
      expect(old.bestStreak, 4);
      expect(old.lang, 'ja');
      expect(old.badges, isEmpty);
    });
  });
}
