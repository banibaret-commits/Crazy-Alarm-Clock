import 'package:flutter/material.dart';

import '../models/progress_models.dart';

/// Small "+XP / Level up!" popup shown after a successful alarm session.
Future<void> showSessionReward(BuildContext context, SessionResult result) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(
        result.leveledUp ? Icons.military_tech : Icons.bolt,
        size: 48,
        color: Theme.of(ctx).colorScheme.primary,
      ),
      title: Text(result.leveledUp ? 'Level up! You are now level ${result.newLevel}' : '+${result.xpEarned} XP'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (result.leveledUp) Text('+${result.xpEarned} XP earned'),
          Text('🔥 ${result.streak}-day streak'),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Nice!')),
      ],
    ),
  );
}
