import 'package:flutter/material.dart';

import 'course.dart';
import 'stats.dart';

/// What a badge needs to know to decide whether it has been earned.
class BadgeContext {
  const BadgeContext({required this.stats, required this.completedUnits, required this.courses});

  final Stats stats;
  final Set<String> completedUnits;
  final List<Course> courses;

  int get unitsDone => completedUnits.length;

  /// True when every unit of the course with [courseId] is finished.
  bool courseDone(String courseId) {
    for (final course in courses) {
      if (course.id != courseId) continue;
      return course.units.isNotEmpty &&
          course.units.every((u) => completedUnits.contains(course.keyFor(u)));
    }
    return false;
  }

  /// True when at least one unit of any course in [lang] is finished.
  bool languageStarted(String lang) {
    return courses.any(
      (c) => c.lang == lang && c.units.any((u) => completedUnits.contains(c.keyFor(u))),
    );
  }
}

class BadgeDef {
  const BadgeDef({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.earned,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool Function(BadgeContext) earned;
}

/// All badges: the fixed milestones, then one "finished this course" badge per course.
List<BadgeDef> buildBadges(List<Course> courses) {
  return [
    BadgeDef(
      id: 'first_lesson',
      title: 'First steps',
      description: 'Finish your first lesson.',
      icon: Icons.flag,
      earned: (c) => c.unitsDone >= 1,
    ),
    BadgeDef(
      id: 'lessons_10',
      title: 'Getting going',
      description: 'Finish 10 lessons.',
      icon: Icons.directions_walk,
      earned: (c) => c.unitsDone >= 10,
    ),
    BadgeDef(
      id: 'lessons_50',
      title: 'Dedicated',
      description: 'Finish 50 lessons.',
      icon: Icons.school,
      earned: (c) => c.unitsDone >= 50,
    ),
    BadgeDef(
      id: 'lessons_100',
      title: 'Century',
      description: 'Finish 100 lessons.',
      icon: Icons.military_tech,
      earned: (c) => c.unitsDone >= 100,
    ),
    BadgeDef(
      id: 'both_languages',
      title: 'Two languages',
      description: 'Finish a lesson in both Japanese and Mandarin.',
      icon: Icons.translate,
      earned: (c) => c.languageStarted('ja') && c.languageStarted('zh'),
    ),
    BadgeDef(
      id: 'streak_3',
      title: '3-day streak',
      description: 'Practise three days in a row.',
      icon: Icons.local_fire_department,
      earned: (c) => c.stats.bestStreak >= 3,
    ),
    BadgeDef(
      id: 'streak_7',
      title: 'One week',
      description: 'Practise seven days in a row.',
      icon: Icons.local_fire_department,
      earned: (c) => c.stats.bestStreak >= 7,
    ),
    BadgeDef(
      id: 'streak_30',
      title: 'One month',
      description: 'Practise thirty days in a row.',
      icon: Icons.whatshot,
      earned: (c) => c.stats.bestStreak >= 30,
    ),
    BadgeDef(
      id: 'goal_1',
      title: 'Goal reached',
      description: 'Reach your daily goal once.',
      icon: Icons.track_changes,
      earned: (c) => c.stats.goalDays >= 1,
    ),
    BadgeDef(
      id: 'goal_7',
      title: 'Goal habit',
      description: 'Reach your daily goal on 7 days.',
      icon: Icons.event_available,
      earned: (c) => c.stats.goalDays >= 7,
    ),
    BadgeDef(
      id: 'goal_30',
      title: 'Goal master',
      description: 'Reach your daily goal on 30 days.',
      icon: Icons.emoji_events,
      earned: (c) => c.stats.goalDays >= 30,
    ),
    BadgeDef(
      id: 'level_5',
      title: 'Level 5',
      description: 'Reach level 5 (400 XP).',
      icon: Icons.bolt,
      earned: (c) => c.stats.level >= 5,
    ),
    BadgeDef(
      id: 'level_10',
      title: 'Level 10',
      description: 'Reach level 10 (900 XP).',
      icon: Icons.stars,
      earned: (c) => c.stats.level >= 10,
    ),
    BadgeDef(
      id: 'reviews_100',
      title: 'Reviewer',
      description: 'Review 100 flashcards.',
      icon: Icons.style,
      earned: (c) => c.stats.reviews >= 100,
    ),
    BadgeDef(
      id: 'reviews_500',
      title: 'Memory builder',
      description: 'Review 500 flashcards.',
      icon: Icons.psychology,
      earned: (c) => c.stats.reviews >= 500,
    ),
    BadgeDef(
      id: 'written_10',
      title: 'Pen in hand',
      description: 'Write 10 characters from memory.',
      icon: Icons.edit,
      earned: (c) => c.stats.written >= 10,
    ),
    BadgeDef(
      id: 'written_50',
      title: 'Calligrapher',
      description: 'Write 50 characters from memory.',
      icon: Icons.brush,
      earned: (c) => c.stats.written >= 50,
    ),
    BadgeDef(
      id: 'spoken_10',
      title: 'Out loud',
      description: 'Say 10 phrases aloud and get them right.',
      icon: Icons.record_voice_over,
      earned: (c) => c.stats.spoken >= 10,
    ),
    BadgeDef(
      id: 'spoken_50',
      title: 'Chatterbox',
      description: 'Say 50 phrases aloud and get them right.',
      icon: Icons.campaign,
      earned: (c) => c.stats.spoken >= 50,
    ),
    for (final course in courses)
      if (course.units.isNotEmpty)
        BadgeDef(
          id: 'course:${course.id}',
          title: 'Finished: ${course.title}',
          description: 'Finish every unit of "${course.title}".',
          icon: Icons.verified,
          earned: (c) => c.courseDone(course.id),
        ),
  ];
}
