import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/calendar_account.dart';

class CalendarFilterChips extends StatelessWidget {
  const CalendarFilterChips({
    super.key,
    required this.calendars,
    required this.onToggle,
    required this.onManage,
  });

  final List<CalendarAccount> calendars;
  final ValueChanged<String> onToggle;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final cal in calendars)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: cal.isVisible,
                label: Text(cal.name),
                avatar: CircleAvatar(backgroundColor: AppColors.fromHex(cal.colorHex), radius: 6),
                onSelected: (_) => onToggle(cal.id),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.tune, size: 18),
            label: const Text('Manage'),
            onPressed: onManage,
          ),
        ],
      ),
    );
  }
}
