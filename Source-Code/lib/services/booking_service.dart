import '../core/utils/date_time_utils.dart';
import '../core/utils/id_generator.dart';
import '../models/booking_link_config.dart';
import '../models/calendar_event.dart';
import '../models/scheduling_preferences.dart';
import '../models/slot_suggestion.dart';
import 'slot_finder_service.dart';

class BookingService {
  const BookingService();

  String bookingUrl(BookingLinkConfig config) => config.publicUrl;

  List<SlotSuggestion> availableBookingSlots({
    required BookingLinkConfig config,
    required SchedulingPreferences preferences,
    required List<CalendarEvent> events,
    required List<String> activeCalendarIds,
    required DateTime from,
    required int durationMinutes,
  }) {
    final to = DateTimeUtils.dateOnly(from).add(Duration(days: config.daysAhead));
    final slots = const SlotFinderService().findSlots(
      events: events,
      activeCalendarIds: activeCalendarIds,
      from: from,
      to: to,
      durationMinutes: durationMinutes,
      workStartMinute: preferences.workStartMinute,
      workEndMinute: preferences.workEndMinute,
      preferredStartMinute: preferences.preferredMeetingStartMinute,
      preferredEndMinute: preferences.preferredMeetingEndMinute,
      bufferMinutes: config.requireBuffer ? preferences.bufferMinutes : 0,
      avoidBackToBack: preferences.avoidBackToBack,
      limit: 100,
    );

    final byDayCount = <String, int>{};
    final filtered = <SlotSuggestion>[];
    for (final slot in slots) {
      final key = DateTimeUtils.dateOnly(slot.startTime).toIso8601String();
      final count = byDayCount[key] ?? 0;
      if (count >= config.maxPerDay) continue;
      byDayCount[key] = count + 1;
      filtered.add(slot);
    }
    return filtered;
  }

  CalendarEvent createBooking({
    required String calendarId,
    required DateTime start,
    required int durationMinutes,
    required String guestName,
    String note = '',
  }) {
    return CalendarEvent(
      id: IdGenerator.next('booking'),
      calendarId: calendarId,
      title: 'Booking: $guestName',
      description: note.isEmpty ? 'Booked via CalendarCraft link.' : note,
      startTime: start,
      endTime: start.add(Duration(minutes: durationMinutes)),
      type: EventType.booked,
      location: 'Online meeting',
      inviteeName: guestName,
      isProtected: false,
    );
  }
}
