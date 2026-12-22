import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/date_time_utils.dart';
import '../models/conflict_info.dart';

class ConflictBanner extends StatelessWidget {
  const ConflictBanner({super.key, required this.conflict, this.onPickAlternative});

  final ConflictInfo conflict;
  final ValueChanged<DateTime>? onPickAlternative;

  @override
  Widget build(BuildContext context) {
    if (!conflict.hasConflict) return const SizedBox.shrink();
    final names = conflict.overlappingEvents.map((e) => e.title).join(', ');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.conflict.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.conflict.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.conflict),
              SizedBox(width: 8),
              Expanded(child: Text('Double booking detected', style: TextStyle(fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 6),
          Text('Overlaps with: $names'),
          if (conflict.suggestedAlternatives.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('Suggested free times:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final alt in conflict.suggestedAlternatives)
                  ActionChip(
                    label: Text(DateTimeUtils.time.format(alt.startTime)),
                    onPressed: onPickAlternative == null ? null : () => onPickAlternative!(alt.startTime),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
