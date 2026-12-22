import '../models/calendar_event.dart';
import '../models/conflict_info.dart';
import 'slot_finder_service.dart';

class ConflictDetector {
  const ConflictDetector();

  ConflictInfo evaluate({
    required DateTime start,
    required DateTime end,
    required List<CalendarEvent> existingEvents,
    required List<String> activeCalendarIds,
    String? ignoreEventId,
    int bufferMinutes = 0,
  }) {
    final overlaps = existingEvents.where((event) {
      if (ignoreEventId != null && event.id == ignoreEventId) return false;
      if (!activeCalendarIds.contains(event.calendarId)) return false;
      final bufferedStart = start.subtract(Duration(minutes: bufferMinutes));
      final bufferedEnd = end.add(Duration(minutes: bufferMinutes));
      return bufferedStart.isBefore(event.endTime) &&
          bufferedEnd.isAfter(event.startTime);
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    if (overlaps.isEmpty) return ConflictInfo.none;

    final duration = end.difference(start).inMinutes;
    final alternatives = SlotFinderService().findSlots(
      events: existingEvents,
      activeCalendarIds: activeCalendarIds,
      from: start,
      to: start.add(const Duration(days: 2)),
      durationMinutes: duration <= 0 ? 30 : duration,
      workStartMinute: start.hour * 60 + start.minute < 8 * 60 ? 8 * 60 : 8 * 60,
      workEndMinute: 20 * 60,
      preferredStartMinute: 9 * 60,
      preferredEndMinute: 17 * 60,
      bufferMinutes: bufferMinutes,
      avoidBackToBack: bufferMinutes > 0,
      limit: 3,
      ignoreEventId: ignoreEventId,
    );

    return ConflictInfo(
      hasConflict: true,
      overlappingEvents: overlaps,
      suggestedAlternatives: alternatives,
    );
  }
}
