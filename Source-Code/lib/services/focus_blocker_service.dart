import '../core/utils/date_time_utils.dart';
import '../core/utils/id_generator.dart';
import '../models/calendar_event.dart';
import '../models/focus_rule.dart';
import 'slot_finder_service.dart';

class FocusBlockerService {
  const FocusBlockerService();

  List<CalendarEvent> generateBlocks({
    required DateTime day,
    required List<CalendarEvent> existingEvents,
    required List<String> activeCalendarIds,
    required FocusRule rule,
    required String focusCalendarId,
    int bufferMinutes = 10,
  }) {
    if (!rule.enabled) return const <CalendarEvent>[];
    if (!rule.activeWeekdays.contains(day.weekday)) return const <CalendarEvent>[];

    final dayStart = DateTimeUtils.dateOnly(day);
    final existingFocusMinutes = existingEvents
        .where((e) =>
            e.calendarId == focusCalendarId &&
            e.type == EventType.focus &&
            DateTimeUtils.sameDay(e.startTime, dayStart))
        .fold<int>(0, (sum, e) => sum + e.durationMinutes);

    var remaining = rule.dailyGoalMinutes - existingFocusMinutes;
    if (remaining <= 0) return const <CalendarEvent>[];

    final candidates = const SlotFinderService().findSlots(
      events: existingEvents,
      activeCalendarIds: activeCalendarIds,
      from: DateTimeUtils.withMinutes(dayStart, rule.preferredStartMinute),
      to: DateTimeUtils.withMinutes(dayStart, rule.preferredEndMinute),
      durationMinutes: rule.minBlockMinutes,
      workStartMinute: rule.preferredStartMinute,
      workEndMinute: rule.preferredEndMinute,
      preferredStartMinute: rule.preferredStartMinute,
      preferredEndMinute: rule.preferredEndMinute,
      bufferMinutes: bufferMinutes,
      avoidBackToBack: true,
      limit: 20,
    );

    final created = <CalendarEvent>[];
    for (final slot in candidates) {
      if (remaining < rule.minBlockMinutes) break;
      final overlapsCreated = created.any((e) =>
          slot.startTime.isBefore(e.endTime) && slot.endTime.isAfter(e.startTime));
      if (overlapsCreated) continue;

      final minutes = remaining >= slot.durationMinutes
          ? slot.durationMinutes
          : rule.minBlockMinutes;
      final end = slot.startTime.add(Duration(minutes: minutes));
      created.add(CalendarEvent(
        id: IdGenerator.next('focus'),
        calendarId: focusCalendarId,
        title: 'Focus block',
        description: 'Auto-protected deep work time.',
        startTime: slot.startTime,
        endTime: end,
        type: EventType.focus,
        location: 'No meetings',
        isProtected: rule.protectFromBooking,
      ));
      remaining -= minutes;
    }
    return created;
  }
}
