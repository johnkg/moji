import '../models/stats.dart';

/// You or one of your friends, as the server last told us.
class Friend {
  const Friend({
    required this.code,
    required this.name,
    required this.streak,
    required this.level,
    required this.me,
    required this.days,
  });

  final String code;
  final String name;
  final int streak;
  final int level;
  final bool me;

  /// XP by day (yyyy-mm-dd), the last few weeks.
  final Map<String, int> days;

  factory Friend.fromJson(Map<String, dynamic> json) {
    final raw = (json['days'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    return Friend(
      code: json['code'] as String,
      name: json['name'] as String,
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      me: json['me'] == true,
      days: {for (final e in raw.entries) e.key: (e.value as num).toInt()},
    );
  }

  /// XP on the day [day] falls on.
  int xpOn(DateTime day) => days[Stats.dayKey(day)] ?? 0;

  bool studiedOn(DateTime day) => xpOn(day) > 0;
}

/// Monday of the week [day] is in, at midnight. The week for rankings runs Monday to Sunday.
DateTime weekStart(DateTime day) => DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));

/// XP earned so far in the week [now] is in.
int weekXp(Friend f, DateTime now) {
  final start = weekStart(now);
  var total = 0;
  for (var i = 0; i < 7; i++) {
    total += f.xpOn(DateTime(start.year, start.month, start.day + i));
  }
  return total;
}

/// Everyone ordered by XP this week, then by streak, then by name. A tie keeps
/// the people tied, so [ranks] gives them the same place.
List<Friend> ranking(List<Friend> people, DateTime now) {
  final sorted = [...people];
  sorted.sort((a, b) {
    final byXp = weekXp(b, now).compareTo(weekXp(a, now));
    if (byXp != 0) return byXp;
    final byStreak = b.streak.compareTo(a.streak);
    if (byStreak != 0) return byStreak;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return sorted;
}

/// The place of each person in [sorted] (1 for the first), equal XP sharing a place.
List<int> ranks(List<Friend> sorted, DateTime now) {
  final out = <int>[];
  for (var i = 0; i < sorted.length; i++) {
    if (i > 0 && weekXp(sorted[i], now) == weekXp(sorted[i - 1], now)) {
      out.add(out[i - 1]);
    } else {
      out.add(i + 1);
    }
  }
  return out;
}

/// Days in a row that both of you studied. Today counts once you both have,
/// and until then the run up to yesterday is still alive.
int togetherStreak(Friend me, Friend other, DateTime now) {
  var day = DateTime(now.year, now.month, now.day);
  if (!(me.studiedOn(day) && other.studiedOn(day))) {
    day = DateTime(day.year, day.month, day.day - 1);
  }
  var count = 0;
  while (me.studiedOn(day) && other.studiedOn(day)) {
    count++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return count;
}
