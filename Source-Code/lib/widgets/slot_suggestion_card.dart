import 'package:flutter/material.dart';

import '../core/utils/date_time_utils.dart';
import '../models/slot_suggestion.dart';

class SlotSuggestionCard extends StatelessWidget {
  const SlotSuggestionCard({
    super.key,
    required this.slot,
    required this.onSchedule,
  });

  final SlotSuggestion slot;
  final VoidCallback onSchedule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateTimeUtils.dateTime.format(slot.startTime),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('${slot.score}%', style: TextStyle(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${DateTimeUtils.formatRange(slot.startTime, slot.endTime)} • ${slot.durationMinutes} min',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: slot.reasons.take(3).map((r) => Chip(label: Text(r, style: const TextStyle(fontSize: 11)))).toList(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: onSchedule,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Schedule'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
