import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/stats.dart';

/// A bar chart of XP by day. A day at the goal is a full-colour bar with a tick, so the goal is not
/// shown by tint alone. Each bar reads aloud as "Monday: 30 XP, goal reached".
class XpBars extends StatelessWidget {
  const XpBars({
    super.key,
    required this.days,
    required this.goal,
    this.barArea = 90,
    this.barWidth = 22,
  });

  final List<MapEntry<DateTime, int>> days;
  final int goal;
  final double barArea;
  final double barWidth;

  static const List<String> _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _names = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];

  /// What the chart says in one breath, for a screen reader.
  static String summary(List<MapEntry<DateTime, int>> days, int goal) {
    final reached = days.where((e) => e.value >= goal).length;
    final total = days.fold<int>(0, (s, e) => s + e.value);
    return '$total XP over ${days.length} days, goal reached on $reached.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = math.max(goal, days.fold<int>(1, (m, e) => math.max(m, e.value)));
    return Semantics(
      container: true,
      label: summary(days, goal),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final day in days)
            Expanded(
              child: Semantics(
                container: true,
                label: '${_names[day.key.weekday - 1]}: ${day.value} XP'
                    '${day.value >= goal ? ', goal reached' : ''}',
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 16,
                        child: day.value >= goal
                            ? Icon(Icons.check_circle, size: 14, color: theme.colorScheme.primary)
                            : null,
                      ),
                      Text('${day.value}', style: theme.textTheme.labelSmall),
                      const SizedBox(height: 2),
                      SizedBox(
                        height: barArea,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: barWidth,
                            height: day.value == 0 ? 3 : math.max(3, barArea * day.value / top),
                            decoration: BoxDecoration(
                              color: day.value >= goal
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.primary.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(_letters[day.key.weekday - 1], style: theme.textTheme.labelMedium),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
