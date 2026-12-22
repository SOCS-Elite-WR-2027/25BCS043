import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/date_time_utils.dart';
import '../models/calendar_account.dart';
import '../models/calendar_event.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.calendar,
    this.onTap,
  });

  final CalendarEvent event;
  final CalendarAccount calendar;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = event.type == EventType.focus
        ? AppColors.focus
        : AppColors.fromHex(calendar.colorHex);
    final theme = Theme.of(context);
    final icon = switch (event.type) {
      EventType.meeting => Icons.groups_outlined,
      EventType.personal => Icons.person_outline,
      EventType.focus => Icons.shield_outlined,
      EventType.booked => Icons.link_outlined,
    };

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6,
                height: 56,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 18, color: color),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            event.title,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (event.isProtected)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.focus.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text('Protected', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateTimeUtils.formatRange(event.startTime, event.endTime)} • ${calendar.name}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    if (event.location.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(event.location, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
