import 'package:flutter/material.dart';

import '../core/utils/date_time_utils.dart';
import '../models/calendar_event.dart';
import '../state/calendar_controller.dart';
import '../widgets/calendar_filter_chips.dart';
import '../widgets/empty_state.dart';
import '../widgets/event_card.dart';
import 'calendars_manager_screen.dart';
import 'event_editor_screen.dart';

enum _CalendarView { day, week, agenda }

class UnifiedCalendarScreen extends StatefulWidget {
  const UnifiedCalendarScreen({super.key, required this.controller});
  final CalendarController controller;

  @override
  State<UnifiedCalendarScreen> createState() => _UnifiedCalendarScreenState();
}

class _UnifiedCalendarScreenState extends State<UnifiedCalendarScreen> {
  _CalendarView _view = _CalendarView.day;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final events = _eventsForView(c);
        return Column(
          children: [
            const SizedBox(height: 8),
            CalendarFilterChips(
              calendars: c.calendars,
              onToggle: c.toggleCalendar,
              onManage: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CalendarsManagerScreen(controller: c))),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<_CalendarView>(
                      segments: const [
                        ButtonSegment(value: _CalendarView.day, label: Text('Day'), icon: Icon(Icons.view_day_outlined)),
                        ButtonSegment(value: _CalendarView.week, label: Text('Week'), icon: Icon(Icons.view_week_outlined)),
                        ButtonSegment(value: _CalendarView.agenda, label: Text('Agenda'), icon: Icon(Icons.view_agenda_outlined)),
                      ],
                      selected: {_view},
                      onSelectionChanged: (s) => setState(() => _view = s.first),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => c.setSelectedDay(c.selectedDay.subtract(Duration(days: _view == _CalendarView.week ? 7 : 1))),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: c.selectedDay,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) c.setSelectedDay(picked);
                      },
                      child: Column(
                        children: [
                          Text(
                            _view == _CalendarView.week ? _weekLabel(c.selectedDay) : DateTimeUtils.dayLabel.format(c.selectedDay),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            textAlign: TextAlign.center,
                          ),
                          Text('${c.visibleCalendars.length} calendars visible', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.today_outlined), onPressed: () => c.setSelectedDay(DateTime.now())),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => c.setSelectedDay(c.selectedDay.add(Duration(days: _view == _CalendarView.week ? 7 : 1))),
                  ),
                ],
              ),
            ),
            Expanded(
              child: events.isEmpty
                  ? EmptyState(
                      icon: Icons.event_available_outlined,
                      title: 'No events in this view',
                      message: 'Your visible calendars are clear here. Add an event or turn on more calendars.',
                      action: FilledButton.icon(
                        onPressed: () => _openEditor(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add event'),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        final showHeader = _view != _CalendarView.day &&
                            (index == 0 || !DateTimeUtils.sameDay(events[index - 1].startTime, event.startTime));
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showHeader)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                                child: Text(
                                  DateTimeUtils.dayLabel.format(event.startTime),
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            EventCard(
                              event: event,
                              calendar: c.calendarById(event.calendarId),
                              onTap: () => _openEditor(context, existing: event),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  List<CalendarEvent> _eventsForView(CalendarController c) {
    switch (_view) {
      case _CalendarView.day:
        return c.eventsForDay(c.selectedDay);
      case _CalendarView.week:
        return c.eventsForWeek(c.selectedDay);
      case _CalendarView.agenda:
        return c.upcomingEvents();
    }
  }

  String _weekLabel(DateTime day) {
    final start = DateTimeUtils.dateOnly(day).subtract(Duration(days: day.weekday - 1));
    final end = start.add(const Duration(days: 6));
    return '${DateTimeUtils.monthDay.format(start)} - ${DateTimeUtils.monthDay.format(end)}';
  }

  Future<void> _openEditor(BuildContext context, {CalendarEvent? existing}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventEditorScreen(
          controller: widget.controller,
          existing: existing,
          initialStart: DateTime(
            widget.controller.selectedDay.year,
            widget.controller.selectedDay.month,
            widget.controller.selectedDay.day,
            9,
          ),
        ),
      ),
    );
  }
}
