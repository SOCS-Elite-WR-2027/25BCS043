import 'package:flutter/material.dart';

import '../core/utils/date_time_utils.dart';
import '../core/utils/id_generator.dart';
import '../models/calendar_event.dart';
import '../models/conflict_info.dart';
import '../state/calendar_controller.dart';
import '../widgets/conflict_banner.dart';

class EventEditorScreen extends StatefulWidget {
  const EventEditorScreen({super.key, required this.controller, this.existing, this.initialStart});
  final CalendarController controller;
  final CalendarEvent? existing;
  final DateTime? initialStart;

  @override
  State<EventEditorScreen> createState() => _EventEditorScreenState();
}

class _EventEditorScreenState extends State<EventEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _location;
  late String _calendarId;
  late DateTime _start;
  late DateTime _end;
  late EventType _type;
  ConflictInfo _conflict = ConflictInfo.none;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    final e = widget.existing;
    final initial = widget.initialStart ?? DateTime.now().add(const Duration(hours: 1));
    _title = TextEditingController(text: e?.title ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _calendarId = e?.calendarId ?? c.primaryCalendar.id;
    _start = e?.startTime ?? DateTime(initial.year, initial.month, initial.day, initial.hour, (initial.minute ~/ 15) * 15);
    _end = e?.endTime ?? _start.add(Duration(minutes: c.preferences.defaultDurationMinutes));
    _type = e?.type ?? EventType.meeting;
    _refreshConflict();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  void _refreshConflict() {
    setState(() {
      _conflict = widget.controller.checkConflict(
        start: _start,
        end: _end,
        ignoreEventId: widget.existing?.id,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New event' : 'Edit event'),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await c.deleteEvent(widget.existing!.id);
                if (mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ConflictBanner(
            conflict: _conflict,
            onPickAlternative: (dt) {
              final dur = _end.difference(_start);
              setState(() {
                _start = dt;
                _end = dt.add(dur);
              });
              _refreshConflict();
            },
          ),
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title', hintText: 'Team meeting')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _calendarId,
            decoration: const InputDecoration(labelText: 'Calendar'),
            items: [for (final cal in c.calendars) DropdownMenuItem(value: cal.id, child: Text(cal.name))],
            onChanged: (v) => setState(() => _calendarId = v ?? _calendarId),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<EventType>(
            value: _type,
            decoration: const InputDecoration(labelText: 'Type'),
            items: EventType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
            onChanged: (v) => setState(() => _type = v ?? _type),
          ),
          const SizedBox(height: 12),
          _DateTimeRow(
            label: 'Start',
            value: _start,
            onPick: (v) {
              final dur = _end.difference(_start);
              setState(() {
                _start = v;
                if (!_end.isAfter(_start)) _end = _start.add(dur.isNegative ? const Duration(minutes: 30) : dur);
              });
              _refreshConflict();
            },
          ),
          const SizedBox(height: 8),
          _DateTimeRow(
            label: 'End',
            value: _end,
            onPick: (v) {
              setState(() => _end = v);
              _refreshConflict();
            },
          ),
          const SizedBox(height: 12),
          TextField(controller: _location, decoration: const InputDecoration(labelText: 'Location')),
          const SizedBox(height: 12),
          TextField(controller: _description, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: Text(_conflict.hasConflict ? 'Pick a free slot to save' : 'Save event'),
          ),
          if (_conflict.hasConflict)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Saving is blocked while this event overlaps another visible calendar event.', textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_end.isBefore(_start) || _end.isAtSameMomentAs(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('End time must be after start time.')));
      return;
    }
    final event = CalendarEvent(
      id: widget.existing?.id ?? IdGenerator.next('evt'),
      calendarId: _calendarId,
      title: _title.text.trim().isEmpty ? 'Untitled event' : _title.text.trim(),
      description: _description.text.trim(),
      startTime: _start,
      endTime: _end,
      type: _type,
      location: _location.text.trim(),
      isProtected: _type == EventType.focus,
    );
    final ok = await widget.controller.saveEvent(event, existingId: widget.existing?.id);
    if (!mounted) return;
    if (!ok) {
      _refreshConflict();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Double booking prevented. Choose a suggested free slot.')));
      return;
    }
    Navigator.pop(context);
  }
}

class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({required this.label, required this.value, required this.onPick});
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text('$label: ${DateTimeUtils.dateTime.format(value)}')),
        TextButton(
          onPressed: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: value,
              firstDate: DateTime(2020),
              lastDate: DateTime(2035),
            );
            if (date == null || !context.mounted) return;
            final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(value));
            if (time == null) return;
            onPick(DateTime(date.year, date.month, date.day, time.hour, time.minute));
          },
          child: const Text('Change'),
        ),
      ],
    );
  }
}
