import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/stats.dart';

String goalLabel(int goal) {
  switch (goal) {
    case 20:
      return 'Relaxed';
    case 30:
      return 'Regular';
    case 50:
      return 'Serious';
    case 100:
      return 'Intense';
    default:
      return 'Custom';
  }
}

/// Lets the learner pick a daily XP goal.
Future<void> showGoalDialog(BuildContext context, AppState app) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return SimpleDialog(
        title: const Text('Daily goal'),
        children: [
          for (final option in Stats.goalOptions)
            SimpleDialogOption(
              onPressed: () {
                app.setGoal(option);
                Navigator.of(dialogContext).pop();
              },
              child: Row(
                children: [
                  Icon(
                    option == app.stats.goal ? Icons.radio_button_checked : Icons.radio_button_off,
                  ),
                  const SizedBox(width: 12),
                  Text('${goalLabel(option)}: $option XP a day'),
                ],
              ),
            ),
        ],
      );
    },
  );
}
