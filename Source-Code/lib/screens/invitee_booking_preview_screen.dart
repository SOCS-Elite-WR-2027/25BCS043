import 'package:flutter/material.dart';

import '../core/utils/date_time_utils.dart';
import '../state/calendar_controller.dart';

class InviteeBookingPreviewScreen extends StatefulWidget {
  const InviteeBookingPreviewScreen({super.key, required this.controller});
  final CalendarController controller;

  @override
  State<InviteeBookingPreviewScreen> createState() => _InviteeBookingPreviewScreenState();
}

class _InviteeBookingPreviewScreenState extends State<InviteeBookingPreviewScreen> {
  late DateTime _day;
  late int _duration;
  final TextEditingController _name = TextEditingController();
  final TextEditingController _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _day = DateTimeUtils.dateOnly(DateTime.now());
    final allowed = widget.controller.bookingConfig.allowedDurationsMinutes;
    _duration = allowed.contains(30) ? 30 : allowed.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final slots = c.bookingSlots(from: _day, durationMinutes: _duration);
        final grouped = <DateTime, List<DateTime>>{};
        for (final s in slots) {
          final key = DateTimeUtils.dateOnly(s.startTime);
          grouped.putIfAbsent(key, () => []).add(s.startTime);
        }
        final days = grouped.keys.toList()..sort();
        return Scaffold(
          appBar: AppBar(title: const Text('Booking preview')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.bookingConfig.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('with ${c.bookingConfig.hostName}'),
                      const SizedBox(height: 4),
                      Text(c.bookingConfig.publicUrl, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Your name (invitee)')),
              const SizedBox(height: 12),
              TextField(controller: _note, decoration: const InputDecoration(labelText: 'Note (optional)')),
              const SizedBox(height: 12),
              const Text('Duration'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final d in c.bookingConfig.allowedDurationsMinutes)
                    ChoiceChip(label: Text('$d min'), selected: _duration == d, onSelected: (_) => setState(() => _duration = d)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text('Available openings', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                  TextButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(context: context, initialDate: _day, firstDate: DateTime.now().subtract(const Duration(days: 1)), lastDate: DateTime.now().add(const Duration(days: 365)));
                      if (picked != null) setState(() => _day = DateTimeUtils.dateOnly(picked));
                    },
                    icon: const Icon(Icons.date_range),
                    label: const Text('Pick date'),
                  ),
                ],
              ),
              if (days.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No openings available for this range. Try another duration or date.', textAlign: TextAlign.center),
                )
              else
                for (final day in days) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 6),
                    child: Text(DateTimeUtils.dayLabel.format(day), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final start in grouped[day]!)
                        ActionChip(
                          label: Text(DateTimeUtils.time.format(start)),
                          onPressed: () => _confirm(start),
                        ),
                    ],
                  ),
                ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirm(DateTime start) async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your name first.')));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm booking'),
        content: Text('Book ${DateTimeUtils.dateTime.format(start)} for $_duration minutes?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm')),
        ],
      ),
    );
    if (ok != true) return;
    final saved = await widget.controller.bookSlot(
      start: start,
      durationMinutes: _duration,
      guestName: name,
      note: _note.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(saved ? 'Booking confirmed and added to the unified calendar.' : 'That slot was just taken. Please pick another.')));
    if (saved) Navigator.pop(context);
  }
}
