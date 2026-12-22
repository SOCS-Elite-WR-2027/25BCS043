import 'package:flutter/material.dart';

import '../core/utils/date_time_utils.dart';
import '../core/utils/id_generator.dart';
import '../models/calendar_event.dart';
import '../models/slot_suggestion.dart';
import '../state/calendar_controller.dart';
import '../widgets/slot_suggestion_card.dart';

class FreeSlotsScreen extends StatefulWidget {
  const FreeSlotsScreen({super.key, required this.controller});
  final CalendarController controller;

  @override
  State<FreeSlotsScreen> createState() => _FreeSlotsScreenState();
}

class _FreeSlotsScreenState extends State<FreeSlotsScreen> {
  late DateTime _day;
  late int _duration;

  @override
  void initState() {
    super.initState();
    _day = widget.controller.selectedDay;
    _duration = widget.controller.preferences.defaultDurationMinutes;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final slots = c.findFreeSlots(from: _day, durationMinutes: _duration);
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Find the best free time', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Slots are ranked using your working hours, preferred meeting window, and buffer settings.'),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(DateTimeUtils.dayLabel.format(_day)),
                    onPressed: () async {
                      final picked = await showDatePicker(context: context, initialDate: _day, firstDate: DateTime(2020), lastDate: DateTime(2035));
                      if (picked != null) setState(() => _day = picked);
                    },
                  ),
                  for (final d in [15, 30, 45, 60])
                    ChoiceChip(
                      label: Text('${d}m'),
                      selected: _duration == d,
                      onSelected: (_) => setState(() => _duration = d),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (slots.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Text('No free slots found for this range. Try another day or duration.', textAlign: TextAlign.center),
              )
            else
              for (final slot in slots)
                SlotSuggestionCard(
                  slot: slot,
                  onSchedule: () => _schedule(slot),
                ),
          ],
        );
      },
    );
  }

  Future<void> _schedule(SlotSuggestion slot) async {
    final titleCtrl = TextEditingController(text: 'New meeting');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule this slot'),
        content: TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Event title')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Schedule')),
        ],
      ),
    );
    if (ok != true) return;
    final c = widget.controller;
    final event = CalendarEvent(
      id: IdGenerator.next('evt'),
      calendarId: c.primaryCalendar.id,
      title: titleCtrl.text.trim().isEmpty ? 'New meeting' : titleCtrl.text.trim(),
      description: 'Scheduled from smart slot suggestion.',
      startTime: slot.startTime,
      endTime: slot.endTime,
      type: EventType.meeting,
      location: 'Google Meet',
    );
    final saved = await c.saveEvent(event);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(saved ? 'Meeting scheduled.' : 'Could not schedule: slot is no longer free.')));
  }
}
