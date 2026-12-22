import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class FocusProgressCard extends StatelessWidget {
  const FocusProgressCard({
    super.key,
    required this.title,
    required this.minutesDone,
    required this.goalMinutes,
  });

  final String title;
  final int minutesDone;
  final int goalMinutes;

  @override
  Widget build(BuildContext context) {
    final progress = goalMinutes == 0 ? 0.0 : (minutesDone / goalMinutes).clamp(0.0, 1.0);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
                Text('${(progress * 100).round()}%'),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, minHeight: 10, borderRadius: BorderRadius.circular(999), color: AppColors.focus),
            const SizedBox(height: 8),
            Text('$minutesDone / $goalMinutes minutes protected'),
          ],
        ),
      ),
    );
  }
}
