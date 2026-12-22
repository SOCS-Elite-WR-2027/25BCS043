import '../core/utils/id_generator.dart';
import '../models/booking_link_config.dart';
import '../models/calendar_account.dart';
import '../models/calendar_event.dart';
import '../models/focus_rule.dart';
import '../models/scheduling_preferences.dart';
import 'local_storage_repository.dart';

abstract final class SeedData {
  static CalendarStoreSnapshot build({DateTime? now}) {
    final anchor = now ?? DateTime.now();
    final day = DateTime(anchor.year, anchor.month, anchor.day);

    final calendars = <CalendarAccount>[
      const CalendarAccount(
        id: 'cal_work',
        name: 'Work',
        colorHex: '#2563EB',
        isVisible: true,
        isPrimary: true,
        sourceLabel: 'Google Workspace',
      ),
      const CalendarAccount(
        id: 'cal_personal',
        name: 'Personal',
        colorHex: '#9333EA',
        isVisible: true,
        isPrimary: false,
        sourceLabel: 'Personal',
      ),
      const CalendarAccount(
        id: 'cal_family',
        name: 'Family',
        colorHex: '#EA580C',
        isVisible: true,
        isPrimary: false,
        sourceLabel: 'Shared',
      ),
    ];

    DateTime at(int dayOffset, int hour, [int minute = 0]) =>
        day.add(Duration(days: dayOffset, hours: hour, minutes: minute));

    final events = <CalendarEvent>[
      CalendarEvent(
        id: IdGenerator.next('evt'),
        calendarId: 'cal_work',
        title: 'Team standup',
        description: 'Daily sync with the product team.',
        startTime: at(0, 9, 30),
        endTime: at(0, 10, 0),
        type: EventType.meeting,
        location: 'Meet room A',
      ),
      CalendarEvent(
        id: IdGenerator.next('evt'),
        calendarId: 'cal_work',
        title: 'Design review',
        description: 'Review CalendarCraft mobile screens.',
        startTime: at(0, 11, 0),
        endTime: at(0, 12, 0),
        type: EventType.meeting,
        location: 'Zoom',
      ),
      CalendarEvent(
        id: IdGenerator.next('evt'),
        calendarId: 'cal_personal',
        title: 'Gym',
        description: 'Strength session.',
        startTime: at(0, 18, 0),
        endTime: at(0, 19, 0),
        type: EventType.personal,
        location: 'Fitness center',
      ),
      CalendarEvent(
        id: IdGenerator.next('evt'),
        calendarId: 'cal_work',
        title: 'Client planning',
        description: 'Q1 roadmap planning.',
        startTime: at(1, 10, 0),
        endTime: at(1, 11, 0),
        type: EventType.meeting,
        location: 'Google Meet',
      ),
      CalendarEvent(
        id: IdGenerator.next('evt'),
        calendarId: 'cal_family',
        title: 'School pickup',
        description: 'Pick up from school.',
        startTime: at(1, 15, 30),
        endTime: at(1, 16, 0),
        type: EventType.personal,
      ),
      CalendarEvent(
        id: IdGenerator.next('evt'),
        calendarId: 'cal_work',
        title: '1:1 with manager',
        description: 'Weekly check-in.',
        startTime: at(2, 14, 0),
        endTime: at(2, 14, 30),
        type: EventType.meeting,
        location: 'Office',
      ),
    ];

    return CalendarStoreSnapshot(
      calendars: calendars,
      events: events,
      preferences: const SchedulingPreferences(),
      focusRule: const FocusRule(),
      bookingConfig: const BookingLinkConfig(),
    );
  }
}
