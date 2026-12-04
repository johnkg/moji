import 'package:flutter/material.dart';

import '../models/badges.dart';

/// Shown on a finished screen: the daily goal if it was just reached, and any new badges.
class RewardsBanner extends StatelessWidget {
  const RewardsBanner({super.key, required this.goalMet, required this.badges});

  final bool goalMet;
  final List<BadgeDef> badges;

  @override
  Widget build(BuildContext context) {
    if (!goalMet && badges.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        const SizedBox(height: 16),
        if (goalMet)
          Card(
            color: scheme.primaryContainer,
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: const ListTile(
              leading: Icon(Icons.track_changes),
              title: Text('Daily goal reached'),
              subtitle: Text('Nice work. Keep the streak going tomorrow.'),
            ),
          ),
        for (final badge in badges)
          Card(
            color: scheme.tertiaryContainer,
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: Icon(badge.icon),
              title: Text('New badge: ${badge.title}'),
              subtitle: Text(badge.description),
            ),
          ),
      ],
    );
  }
}
