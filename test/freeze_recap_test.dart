import 'package:flutter_test/flutter_test.dart';
import 'package:moji/models/stats.dart';

// Run from the project root: flutter test

/// Studies on [days] days in a row from [start], one earn per day.
Stats _streak(int days, DateTime start, {Stats from = const Stats()}) {
  var s = from;
  for (var i = 0; i < days; i++) {
    s = s.earn(10, DateTime(start.year, start.month, start.day + i, 9));
  }
  return s;
}

void main() {
  final day1 = DateTime(2026, 3, 1);
  DateTime day(int n, [int hour = 12]) => DateTime(2026, 3, n, hour);

  group('streak freeze', () {
    test('one is earned at every seventh day of a streak, up to two', () {
      expect(_streak(6, day1).freezes, 0);
      expect(_streak(7, day1).freezes, 1);
      expect(_streak(14, day1).freezes, 2);
      expect(_streak(21, day1).freezes, 2, reason: 'two is the most you can keep');
    });

    test('one missed day is covered, the streak goes on and the freeze is used up', () {
      var s = _streak(7, day1); // days 1 to 7, one freeze
      expect(s.currentStreak(day(9)), 7, reason: 'day 8 missed, the freeze will cover it');
      expect(s.streakNeedsFreeze(day(9)), isTrue);
      s = s.earn(10, day(9));
      expect(s.streak, 8);
      expect(s.freezes, 0);
      expect(s.freezesUsed, 1);
    });

    test('a streak that is up to date does not need a freeze', () {
      final s = _streak(7, day1);
      expect(s.streakNeedsFreeze(day(7)), isFalse);
      expect(s.streakNeedsFreeze(day(8)), isFalse, reason: 'yesterday was a study day');
      expect(s.currentStreak(day(8)), 7);
    });

    test('more missed days than freezes ends the streak', () {
      final s = _streak(7, day1); // one freeze, days 8 and 9 missed
      expect(s.currentStreak(day(10)), 0);
      final after = s.earn(10, day(10));
      expect(after.streak, 1);
      expect(after.freezes, 1, reason: 'nothing was spent on a streak that was already lost');
      expect(after.bestStreak, 7);
    });

    test('two freezes cover two missed days', () {
      final s = _streak(14, day1); // two freezes, days 15 and 16 missed
      expect(s.currentStreak(day(17)), 14);
      final after = s.earn(10, day(17));
      expect(after.streak, 15);
      expect(after.freezes, 0);
    });

    test('earning twice in one day uses nothing and gives nothing', () {
      final s = _streak(7, day1).earn(5, day(9, 8)).earn(5, day(9, 20));
      expect(s.streak, 8);
      expect(s.freezes, 0);
      expect(s.freezesUsed, 1);
    });

    test('a freeze earned on a day reached after using one is kept', () {
      // 6 days, miss one day with no freeze: streak is lost, so rebuild.
      var s = _streak(6, day1);
      s = s.earn(10, day(8)); // day 7 missed, no freeze: starts again at 1
      expect(s.streak, 1);
      expect(s.freezes, 0);
    });

    test('survives a save and load, and old saves start with none', () {
      final s = _streak(7, day1);
      final back = Stats.fromJson(s.toJson());
      expect(back.freezes, 1);
      expect(back.freezesUsed, 0);
      final old = Stats.fromJson({'xp': 10, 'streak': 3, 'last': '2026-03-09'});
      expect(old.freezes, 0);
    });
  });

  group('weekly recap', () {
    test('adds up the last seven days and compares with the seven before', () {
      var s = const Stats(goal: 20);
      // Previous week: 10 XP on two days. This week: 30, 10, 25 on three days.
      s = s.earn(10, day(1)).earn(10, day(3));
      s = s.earn(30, day(8)).earn(10, day(9)).earn(25, day(11));
      final r = s.recap(day(14));
      expect(r.xp, 65);
      expect(r.previousXp, 20);
      expect(r.activeDays, 3);
      expect(r.goalDays, 2);
      expect(r.bestDayXp, 30);
      expect(r.change, 45);
      expect(r.comparison, '45 XP more than the week before');
    });

    test('says nothing about last week when there was none', () {
      final r = const Stats().earn(10, day(10)).recap(day(10));
      expect(r.previousXp, 0);
      expect(r.comparison, isNull);
    });

    test('summary is a plain sentence', () {
      final s = _streak(3, day1);
      final text = s.recap(day(3)).summary;
      expect(text, 'My week in Moji: 30 XP over 3 of 7 days, 3-day streak, level 1.');
    });
  });
}
