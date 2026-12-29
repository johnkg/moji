import 'custom_deck.dart';
import 'dart:math' as math;
import 'quests.dart';

/// XP, level, daily streak, daily goal, history and badges. Pure data: no clock of its own,
/// so it is easy to test. Everything is saved as one JSON object.
class Stats {
  const Stats({
    this.customDecks = const [],
    this.hiddenGrammarReadings = const {},
    this.bookmarks = const {},
    this.dialogues = const {},
    this.quests = const Quests(),
    this.mistakes = const {},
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
    this.spoken = 0,
    this.badges = const {},
    this.history = const {},
    this.lang = 'ja',
    this.lastCourse,
    this.courseByLanguage = const {},
    this.freezes = 0,
    this.freezesUsed = 0,
  });

  final Set<String> dialogues;

  /// Dictionary entries identified by Deck.keyFor, independent of reviews.
  final Set<String> bookmarks;
  final Set<String> hiddenGrammarReadings;
  final List<CustomDeck> customDecks;
  final Quests quests;
  final Map<String, int> mistakes;
  Quests questsAt(DateTime now) => todayKey == dayKey(now) ? quests : const Quests();

  static const int xpPerLevel = 100;
  static const int defaultGoal = 30;

  /// The daily XP targets offered, from relaxed to intense.
  static const List<int> goalOptions = [20, 30, 50, 100];

  /// How many days of XP history are kept.
  static const int historyDays = 30;

  /// A streak freeze is earned each time the streak reaches a multiple of this.
  static const int freezeEvery = 7;

  /// Freezes that can be saved up at once.
  static const int maxFreezes = 2;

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

  /// Phrases said aloud and recognised as right, for badges.
  final int spoken;

  /// Ids of earned badges.
  final Set<String> badges;

  /// XP by day (yyyy-mm-dd), the last [historyDays] days with activity.
  final Map<String, int> history;

  /// The language shown on the home screen, and the course last worked on.
  final String lang;
  final String? lastCourse;
  final Map<String, String> courseByLanguage;

  // Older saves have just one course, which may belong to the other language.
  String? courseFor(String language) =>
      lastCourse?.startsWith('${language}_') == true ? lastCourse : courseByLanguage[language];

  /// Streak freezes saved up, and how many have been used so far. A freeze
  /// covers one missed day, so a single slip does not end a long streak.
  final int freezes;
  final int freezesUsed;

  int get level => xp ~/ xpPerLevel + 1;
  int get xpIntoLevel => xp % xpPerLevel;

  static String dayKey(DateTime day) {
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    return '${day.year}-$m-$d';
  }

  /// Whole days with no activity between the last active day and [now], not
  /// counting today. Zero when the last activity was today or yesterday.
  int missedDays(DateTime now) {
    final last = lastActiveDay;
    if (last == null) return 0;
    final then = DateTime.parse(last);
    final gap = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(then.year, then.month, then.day))
        .inDays;
    return math.max(0, gap - 1);
  }

  /// The streak to show now. It is alive if the last activity was today or
  /// yesterday, or if saved-up freezes cover every day missed since.
  int currentStreak(DateTime now) {
    if (lastActiveDay == null) return 0;
    return missedDays(now) <= freezes ? streak : 0;
  }

  /// True when the streak is only alive because freezes will cover missed days.
  bool streakNeedsFreeze(DateTime now) => currentStreak(now) > 0 && missedDays(now) > 0 && !activeToday(now);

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

  /// The last seven days, with the seven before for comparison.
  WeekRecap recap(DateTime now) {
    final days = lastDays(14, now).map((e) => e.value).toList();
    final before = days.take(7).toList();
    final week = days.skip(7).toList();
    return WeekRecap(
      xp: week.fold(0, (a, b) => a + b),
      previousXp: before.fold(0, (a, b) => a + b),
      activeDays: week.where((x) => x > 0).length,
      goalDays: week.where((x) => x >= goal).length,
      bestDayXp: week.fold(0, math.max),
      streak: currentStreak(now),
      level: level,
      freezes: freezes,
    );
  }

  /// Adds [amount] XP for activity at [now], updates the streak, the daily total and
  /// the history, and counts [reviews] graded cards and [written] written characters.
  Stats earn(int amount, DateTime now, {int reviews = 0, int written = 0, int spoken = 0}) {
    final today = dayKey(now);
    var nextStreak = streak;
    var nextFreezes = freezes;
    var used = freezesUsed;
    if (lastActiveDay != today) {
      final missed = missedDays(now);
      if (lastActiveDay == null || missed > freezes) {
        nextStreak = 1;
      } else {
        nextStreak = streak + 1;
        nextFreezes -= missed; // each freeze covers one missed day
        used += missed;
      }
      if (nextStreak % freezeEvery == 0) nextFreezes = math.min(maxFreezes, nextFreezes + 1);
    }
    final newToday = xpToday(now) + amount;

    // Count a day towards the goal once, the first time it is reached.
    final reached = newToday >= goal && goalDay != today;

    final newHistory = {...history, today: (history[today] ?? 0) + amount};
    final keys = newHistory.keys.toList()..sort((a, b) => b.compareTo(a));
    final kept = {for (final k in keys.take(historyDays)) k: newHistory[k]!};

    return Stats(
      dialogues: dialogues,
      quests: questsAt(now),
      mistakes: mistakes,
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
      spoken: this.spoken + spoken,
      badges: badges,
      history: kept,
      customDecks: customDecks,
      hiddenGrammarReadings: hiddenGrammarReadings,
      bookmarks: bookmarks,
      lang: lang,
      lastCourse: lastCourse,
      courseByLanguage: courseByLanguage,
      freezes: nextFreezes,
      freezesUsed: used,
    );
  }

  Stats copyWith(
      {Set<String>? dialogues,
      Quests? quests,
      Map<String, int>? mistakes,
      int? goal,
      Set<String>? badges,
      List<CustomDeck>? customDecks,
      Set<String>? hiddenGrammarReadings,
      Set<String>? bookmarks,
      String? lang,
      String? lastCourse}) {
    return Stats(
      dialogues: dialogues ?? this.dialogues,
      quests: quests ?? this.quests,
      mistakes: mistakes ?? this.mistakes,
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
      spoken: spoken,
      badges: badges ?? this.badges,
      history: history,
      customDecks: customDecks ?? this.customDecks,
      hiddenGrammarReadings: hiddenGrammarReadings ?? this.hiddenGrammarReadings,
      bookmarks: bookmarks ?? this.bookmarks,
      lang: lang ?? this.lang,
      lastCourse: lastCourse ?? this.lastCourse,
      courseByLanguage: lastCourse == null ? courseByLanguage : {
        ...courseByLanguage,
        if (this.lastCourse != null) this.lastCourse!.split('_').first: this.lastCourse!,
        lastCourse.split('_').first: lastCourse,
      },
      freezes: freezes,
      freezesUsed: freezesUsed,
    );
  }

  Map<String, dynamic> toJson() => {
        'dialogues': dialogues.toList()..sort(),
        'quests': quests.toJson(),
        'mistakes': mistakes,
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
        'sp': spoken,
        'badges': badges.toList()..sort(),
        'hist': history,
        'customDecks': customDecks.map((d) => d.toJson()).toList(),
        'hiddenGrammarReadings': hiddenGrammarReadings.toList()..sort(),
        'bookmarks': bookmarks.toList()..sort(),
        'lang': lang,
        'course': lastCourse,
        'courseByLanguage': courseByLanguage,
        'fz': freezes,
        'fzu': freezesUsed,
      };

  factory Stats.fromJson(Map<String, dynamic> json) {
    final saved = ((json['bookmarks'] as List?) ?? const []).cast<String>().toSet();
    final streak = (json['streak'] as num?)?.toInt() ?? 0;
    return Stats(
      dialogues: ((json['dialogues'] as List?) ?? const []).cast<String>().toSet(),
      quests: Quests.fromJson(json['quests'] as Map<String, dynamic>? ?? {}),
      mistakes: {
        for (final e in (json['mistakes'] as Map<String, dynamic>? ?? {}).entries)
          if ((e.value as int) > 0) e.key: (e.value as int).clamp(1, 5)
      },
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
      spoken: (json['sp'] as num?)?.toInt() ?? 0,
      badges: ((json['badges'] as List<dynamic>?) ?? const <dynamic>[]).cast<String>().toSet(),
      history: {
        for (final e in ((json['hist'] as Map<String, dynamic>?) ?? const <String, dynamic>{}).entries)
          e.key: (e.value as num).toInt(),
      },
      hiddenGrammarReadings: ((json['hiddenGrammarReadings'] as List?) ?? const []).cast<String>().toSet(),
      bookmarks: saved,
      customDecks: CustomDeck.decode((json['customDecks'] as List?) ?? const [], saved),
      lang: (json['lang'] as String?) ?? 'ja',
      lastCourse: json['course'] as String?,
      courseByLanguage: Map<String, String>.from(json['courseByLanguage'] as Map? ?? const {}),
      freezes: (json['fz'] as num?)?.toInt() ?? 0,
      freezesUsed: (json['fzu'] as num?)?.toInt() ?? 0,
    );
  }
}

/// One week of activity, for the weekly recap.
class WeekRecap {
  const WeekRecap({
    required this.xp,
    required this.previousXp,
    required this.activeDays,
    required this.goalDays,
    required this.bestDayXp,
    required this.streak,
    required this.level,
    required this.freezes,
  });

  final int xp;
  final int previousXp;
  final int activeDays;

  /// Days that reached the daily goal.
  final int goalDays;
  final int bestDayXp;
  final int streak;
  final int level;
  final int freezes;

  /// XP compared with the week before.
  int get change => xp - previousXp;

  /// A line for comparing with last week, or null when there is nothing to compare.
  String? get comparison {
    if (previousXp == 0) return null;
    if (change > 0) return '$change XP more than the week before';
    if (change < 0) return '${-change} XP fewer than the week before';
    return 'The same as the week before';
  }

  /// Plain text to share or paste.
  String get summary {
    final parts = <String>[
      '$xp XP over $activeDays of 7 days',
      if (goalDays > 0) 'daily goal reached $goalDays ${goalDays == 1 ? 'time' : 'times'}',
      if (streak > 0) '$streak-day streak',
      'level $level',
    ];
    return 'My week in Moji: ${parts.join(', ')}.';
  }
}
