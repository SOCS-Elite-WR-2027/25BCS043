import '../core/utils/date_time_utils.dart';
import '../models/calendar_event.dart';
import '../models/slot_suggestion.dart';

class SlotFinderService {
  const SlotFinderService();

  List<SlotSuggestion> findSlots({
    required List<CalendarEvent> events,
    required List<String> activeCalendarIds,
    required DateTime from,
    required DateTime to,
    required int durationMinutes,
    required int workStartMinute,
    required int workEndMinute,
    required int preferredStartMinute,
    required int preferredEndMinute,
    required int bufferMinutes,
    required bool avoidBackToBack,
    int limit = 10,
    String? ignoreEventId,
    bool includeProtectedOnly = false,
  }) {
    final relevant = events.where((e) {
      if (ignoreEventId != null && e.id == ignoreEventId) return false;
      if (!activeCalendarIds.contains(e.calendarId)) return false;
      if (includeProtectedOnly && !e.isProtected) return false;
      return e.endTime.isAfter(from) && e.startTime.isBefore(to);
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    final suggestions = <SlotSuggestion>[];
    var cursor = DateTimeUtils.dateOnly(from);
    final endDay = DateTimeUtils.dateOnly(to);

    while (!cursor.isAfter(endDay)) {
      final windowStart = DateTimeUtils.withMinutes(cursor, workStartMinute);
      final windowEnd = DateTimeUtils.withMinutes(cursor, workEndMinute);
      var slotStart = windowStart.isBefore(from) ? _ceilToStep(from, 15) : windowStart;

      final dayEvents = relevant
          .where((e) => DateTimeUtils.sameDay(e.startTime, cursor) || DateTimeUtils.sameDay(e.endTime, cursor))
          .toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

      while (slotStart.add(Duration(minutes: durationMinutes)).isBefore(windowEnd) ||
          slotStart.add(Duration(minutes: durationMinutes)).isAtSameMomentAs(windowEnd)) {
        final slotEnd = slotStart.add(Duration(minutes: durationMinutes));
        final bufferedStart = slotStart.subtract(Duration(minutes: bufferMinutes));
        final bufferedEnd = slotEnd.add(Duration(minutes: bufferMinutes));

        final conflict = dayEvents.any((e) =>
            bufferedStart.isBefore(e.endTime) && bufferedEnd.isAfter(e.startTime));
        if (!conflict) {
          suggestions.add(_scoreSlot(
            start: slotStart,
            end: slotEnd,
            preferredStartMinute: preferredStartMinute,
            preferredEndMinute: preferredEndMinute,
            bufferMinutes: bufferMinutes,
            avoidBackToBack: avoidBackToBack,
            dayEvents: dayEvents,
          ));
        }
        slotStart = slotStart.add(const Duration(minutes: 15));
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    suggestions.sort((a, b) {
      final score = b.score.compareTo(a.score);
      return score != 0 ? score : a.startTime.compareTo(b.startTime);
    });
    return suggestions.take(limit).toList();
  }

  SlotSuggestion _scoreSlot({
    required DateTime start,
    required DateTime end,
    required int preferredStartMinute,
    required int preferredEndMinute,
    required int bufferMinutes,
    required bool avoidBackToBack,
    required List<CalendarEvent> dayEvents,
  }) {
    var score = 60;
    final reasons = <String>[];
    final startMin = DateTimeUtils.minutesOfDay(start);
    final endMin = DateTimeUtils.minutesOfDay(end);

    if (startMin >= preferredStartMinute && endMin <= preferredEndMinute) {
      score += 25;
      reasons.add('Inside your preferred meeting window');
    } else {
      score -= 10;
      reasons.add('Outside preferred window');
    }

    final touchesEvent = dayEvents.any((e) =>
        e.endTime.isAtSameMomentAs(start) || e.startTime.isAtSameMomentAs(end));
    if (!touchesEvent) {
      score += 10;
      reasons.add('No back-to-back meetings');
    } else if (avoidBackToBack) {
      score -= 15;
      reasons.add('Back-to-back with another event');
    }

    if (bufferMinutes > 0) {
      reasons.add('Includes ${bufferMinutes}m buffer');
      score += 5;
    }

    final hour = start.hour;
    if (hour >= 10 && hour <= 12) {
      score += 5;
      reasons.add('High-energy time of day');
    }

    if (start.isBefore(DateTime.now())) {
      score -= 100;
    }

    return SlotSuggestion(
      startTime: start,
      endTime: end,
      score: score.clamp(0, 100),
      reasons: reasons,
    );
  }

  DateTime _ceilToStep(DateTime value, int stepMinutes) {
    final total = value.hour * 60 + value.minute;
    final rounded = ((total + stepMinutes - 1) ~/ stepMinutes) * stepMinutes;
    return DateTime(value.year, value.month, value.day).add(Duration(minutes: rounded));
  }
}
