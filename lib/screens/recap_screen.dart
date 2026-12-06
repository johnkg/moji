import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../widgets/icon_label.dart';
import '../widgets/xp_bars.dart';
import '../models/stats.dart';

/// The last seven days in one place, with a line to copy and share.
class RecapScreen extends StatelessWidget {
  const RecapScreen({super.key, required this.app, this.clock = DateTime.now});

  final AppState app;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = clock();
    final recap = app.stats.recap(now);
    final days = app.stats.lastDays(7, now);
    final top = days.fold<int>(1, (a, e) => e.value > a ? e.value : a);
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    Widget block(String big, String small) => Expanded(
          child: Column(
            children: [
              Text(big, style: theme.textTheme.headlineMedium),
              Text(small, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Your week')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      block('${recap.xp}', 'XP this week'),
                      block('${recap.activeDays} of 7', 'days you studied'),
                      block('${recap.goalDays}', recap.goalDays == 1 ? 'day at your goal' : 'days at your goal'),
                    ],
                  ),
                  if (recap.comparison != null) ...[
                    const SizedBox(height: 12),
                    Text(recap.comparison!, style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Day by day', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  XpBars(days: days, goal: app.stats.goal, barArea: 80, barWidth: 28),
                  const SizedBox(height: 4),
                  Text('A bar with a tick means you reached your goal.', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.local_fire_department, size: 28, color: streakColor(context)),
              title: Text(recap.streak > 0 ? '${recap.streak}-day streak' : 'No streak right now'),
              subtitle: Text(_streakNote(recap)),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: recap.summary));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied. Paste it anywhere to share your week.')),
                );
              }
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy my week'),
          ),
        ],
      ),
    );
  }

  String _streakNote(WeekRecap recap) {
    final freeze = recap.freezes == 0
        ? 'Reach a ${Stats.freezeEvery}-day streak to earn a streak freeze.'
        : '${recap.freezes} ${recap.freezes == 1 ? 'streak freeze' : 'streak freezes'} saved. One covers a missed day.';
    return freeze;
  }
}
