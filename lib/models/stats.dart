import 'dart:math' as math;

/// XP, level, daily streak, daily goal, history and badges. Pure data: no clock of its own,
/// so it is easy to test. Everything is saved as one JSON object.
class Stats {
  const Stats({
    this.xp = 0,
    this.streak = 0,
    this.lastActiveDay,
    this.bestStreak = 0,
    this.todayKey,
    this.todayXp = 0,
    this.goal = defaultGoal,
    this.goalDays = 0,
    this.goalDay,
    this.reviews = 0,
    this.written = 0,
    this.badges = const {},
    this.history = const {},
    this.lang = 'ja',
    this.lastCourse,
  });

  static const int xpPerLevel = 100;
  static const int defaultGoal = 30;

  /// The daily XP targets offered, from relaxed to intense.
  static const List<int> goalOptions = [20, 30, 50, 100];

  /// How many days of XP history are kept.
  static const int historyDays = 30;

  final int xp;

  /// Days in a row with some activity, as of [lastActiveDay].
  final int streak;

  /// Local calendar day of the last activity, as yyyy-mm-dd.
  final String? lastActiveDay;

  /// The longest streak ever reached.
  final int bestStreak;

  /// The day [todayXp] counts for, and the XP earned on it.
  final String? todayKey;
  final int todayXp;

  /// Daily XP target, how many days it was reached, and the last day it was counted.
  final int goal;
  final int goalDays;
  final String? goalDay;

  /// Flashcards graded and characters written, for badges.
  final int reviews;
  final int written;

  /// Ids of earned badges.
  final Set<String> badges;

  /// XP by day (yyyy-mm-dd), the last [historyDays] days with activity.
  final Map<String, int> history;

  /// The language shown on the home screen, and the course last worked on.
  final String lang;
  final String? lastCourse;

  int get level => xp ~/ xpPerLevel + 1;
  int get xpIntoLevel => xp % xpPerLevel;

  static String dayKey(DateTime day) {
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    return '${day.year}-$m-$d';
  }

  /// The streak to show now. It is still alive if the last activity was today
  /// or yesterday; after a missed day it has ended.
  int currentStreak(DateTime now) {
    final last = lastActiveDay;
    if (last == null) return 0;
    final today = dayKey(now);
    final yesterday = dayKey(DateTime(now.year, now.month, now.day - 1));
    return (last == today || last == yesterday) ? streak : 0;
  }

  /// True when something was already done today.
  bool activeToday(DateTime now) => lastActiveDay == dayKey(now);

  /// XP earned today.
  int xpToday(DateTime now) => todayKey == dayKey(now) ? todayXp : 0;

  /// True when today's XP has reached the goal.
  bool goalMetToday(DateTime now) => xpToday(now) >= goal;

  /// XP for each of the last [days] days, oldest first, ending today.
  List<MapEntry<DateTime, int>> lastDays(int days, DateTime now) {
    return [
      for (var i = days - 1; i >= 0; i--)
        MapEntry(
          DateTime(now.year, now.month, now.day - i),
          history[dayKey(DateTime(now.year, now.month, now.day - i))] ?? 0,
        ),
    ];
  }

  /// Adds [amount] XP for activity at [now], updates the streak, the daily total and
  /// the history, and counts [reviews] graded cards and [written] written characters.
  Stats earn(int amount, DateTime now, {int reviews = 0, int written = 0}) {
    final today = dayKey(now);
    final int nextStreak = lastActiveDay == today ? streak : currentStreak(now) + 1;
    final newToday = xpToday(now) + amount;

    // Count a day towards the goal once, the first time it is reached.
    final reached = newToday >= goal && goalDay != today;

    final newHistory = {...history, today: (history[today] ?? 0) + amount};
    final keys = newHistory.keys.toList()..sort((a, b) => b.compareTo(a));
    final kept = {for (final k in keys.take(historyDays)) k: newHistory[k]!};

    return Stats(
      xp: xp + amount,
      streak: nextStreak,
      lastActiveDay: today,
      bestStreak: math.max(bestStreak, nextStreak),
      todayKey: today,
      todayXp: newToday,
      goal: goal,
      goalDays: goalDays + (reached ? 1 : 0),
      goalDay: reached ? today : goalDay,
      reviews: this.reviews + reviews,
      written: this.written + written,
      badges: badges,
      history: kept,
      lang: lang,
      lastCourse: lastCourse,
    );
  }

  Stats copyWith({int? goal, Set<String>? badges, String? lang, String? lastCourse}) {
    return Stats(
      xp: xp,
      streak: streak,
      lastActiveDay: lastActiveDay,
      bestStreak: bestStreak,
      todayKey: todayKey,
      todayXp: todayXp,
      goal: goal ?? this.goal,
      goalDays: goalDays,
      goalDay: goalDay,
      reviews: reviews,
      written: written,
      badges: badges ?? this.badges,
      history: history,
      lang: lang ?? this.lang,
      lastCourse: lastCourse ?? this.lastCourse,
    );
  }

  Map<String, dynamic> toJson() => {
        'xp': xp,
        'streak': streak,
        'last': lastActiveDay,
        'best': bestStreak,
        'tk': todayKey,
        'tx': todayXp,
        'goal': goal,
        'gd': goalDays,
        'gday': goalDay,
        'rev': reviews,
        'wr': written,
        'badges': badges.toList()..sort(),
        'hist': history,
        'lang': lang,
        'course': lastCourse,
      };

  factory Stats.fromJson(Map<String, dynamic> json) {
    final streak = (json['streak'] as num?)?.toInt() ?? 0;
    return Stats(
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      streak: streak,
      lastActiveDay: json['last'] as String?,
      // Saved before best streaks existed: the current streak is the best known.
      bestStreak: (json['best'] as num?)?.toInt() ?? streak,
      todayKey: json['tk'] as String?,
      todayXp: (json['tx'] as num?)?.toInt() ?? 0,
      goal: (json['goal'] as num?)?.toInt() ?? defaultGoal,
      goalDays: (json['gd'] as num?)?.toInt() ?? 0,
      goalDay: json['gday'] as String?,
      reviews: (json['rev'] as num?)?.toInt() ?? 0,
      written: (json['wr'] as num?)?.toInt() ?? 0,
      badges: ((json['badges'] as List<dynamic>?) ?? const <dynamic>[]).cast<String>().toSet(),
      history: {
        for (final e in ((json['hist'] as Map<String, dynamic>?) ?? const <String, dynamic>{}).entries)
          e.key: (e.value as num).toInt(),
      },
      lang: (json['lang'] as String?) ?? 'ja',
      lastCourse: json['course'] as String?,
    );
  }
}
