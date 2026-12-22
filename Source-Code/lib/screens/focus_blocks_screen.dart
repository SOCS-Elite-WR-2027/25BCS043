import 'package:flutter/material.dart';

import '../core/utils/date_time_utils.dart';
import '../models/calendar_event.dart';
import '../state/calendar_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/event_card.dart';
import '../widgets/focus_progress_card.dart';

class FocusBlocksScreen extends StatefulWidget {
  const FocusBlocksScreen({super.key, required this.controller});
  final CalendarController controller;

  @override
  State<FocusBlocksScreen> createState() => _FocusBlocksScreenState();
}

class _FocusBlocksScreenState extends State<FocusBlocksScreen> {
  late DateTime _day;

  @override
  void initState() {
    super.initState();
    _day = widget.controller.selectedDay;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final rule = c.focusRule;
        final blocks = c.eventsForDay(_day, onlyVisible: false).where((e) => e.type == EventType.focus).toList();
        final dayMinutes = c.focusMinutesForDay(_day);
        final weekMinutes = c.focusMinutesForWeek(_day);
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Protect your focus time', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('CalendarCraft finds open gaps and blocks them automatically so meetings do not steal your deep work.'),
            ),
            FocusProgressCard(title: 'Today\'s focus goal', minutesDone: dayMinutes, goalMinutes: rule.dailyGoalMinutes),
            FocusProgressCard(title: 'This week\'s focus', minutesDone: weekMinutes, goalMinutes: rule.dailyGoalMinutes * 5),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Auto-protect focus time'),
                        subtitle: const Text('Block free gaps that fit your rules'),
                        value: rule.enabled,
                        onChanged: (v) => c.updateFocusRule(rule.copyWith(enabled: v)),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Protect from booking link'),
                        subtitle: const Text('Focus blocks stay unavailable to invitees'),
                        value: rule.protectFromBooking,
                        onChanged: (v) => c.updateFocusRule(rule.copyWith(protectFromBooking: v)),
                      ),
                      Row(
                        children: [
                          Expanded(child: Text('Daily goal: ${rule.dailyGoalMinutes} min')),
                          DropdownButton<int>(
                            value: rule.dailyGoalMinutes,
                            items: const [60, 90, 120, 180, 240]
                                .map((m) => DropdownMenuItem(value: m, child: Text('$m min')))
                                .toList(),
                            onChanged: (v) => c.updateFocusRule(rule.copyWith(dailyGoalMinutes: v ?? rule.dailyGoalMinutes)),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(child: Text('Minimum block: ${rule.minBlockMinutes} min')),
                          DropdownButton<int>(
                            value: rule.minBlockMinutes,
                            items: const [30, 45, 60, 90]
                                .map((m) => DropdownMenuItem(value: m, child: Text('$m min')))
                                .toList(),
                            onChanged: (v) => c.updateFocusRule(rule.copyWith(minBlockMinutes: v ?? rule.minBlockMinutes)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showDatePicker(context: context, initialDate: _day, firstDate: DateTime(2020), lastDate: DateTime(2035));
                                if (picked != null) setState(() => _day = picked);
                              },
                              icon: const Icon(Icons.calendar_today_outlined),
                              label: Text(DateTimeUtils.monthDay.format(_day)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () async {
                                final count = await c.autoBlockFocusForDay(_day);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(count == 0 ? 'No free gaps matched your focus rules.' : 'Added $count focus block(s).')),
                                );
                              },
                              icon: const Icon(Icons.auto_fix_high),
                              label: const Text('Auto-block'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text('Focus blocks for ${DateTimeUtils.dayLabel.format(_day)}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            if (blocks.isEmpty)
              const EmptyState(icon: Icons.shield_moon_outlined, title: 'No focus blocks yet', message: 'Use Auto-block to reserve deep work time.')
            else
              for (final block in blocks)
                EventCard(
                  event: block,
                  calendar: c.calendarById(block.calendarId),
                  onTap: () {},
                ),
          ],
        );
      },
    );
  }
}
