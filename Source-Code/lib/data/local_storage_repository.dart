import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking_link_config.dart';
import '../models/calendar_account.dart';
import '../models/calendar_event.dart';
import '../models/focus_rule.dart';
import '../models/scheduling_preferences.dart';
import 'seed_data.dart';

class CalendarStoreSnapshot {
  const CalendarStoreSnapshot({
    required this.calendars,
    required this.events,
    required this.preferences,
    required this.focusRule,
    required this.bookingConfig,
  });

  final List<CalendarAccount> calendars;
  final List<CalendarEvent> events;
  final SchedulingPreferences preferences;
  final FocusRule focusRule;
  final BookingLinkConfig bookingConfig;
}

class LocalStorageRepository {
  static const String _key = 'calendarcraft_store_v1';

  Future<CalendarStoreSnapshot> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      final seeded = SeedData.build();
      await save(seeded);
      return seeded;
    }
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return CalendarStoreSnapshot(
        calendars: (json['calendars'] as List<dynamic>? ?? const [])
            .map((e) => CalendarAccount.fromJson(e as Map<String, dynamic>))
            .toList(),
        events: (json['events'] as List<dynamic>? ?? const [])
            .map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
        preferences: SchedulingPreferences.fromJson(
          json['preferences'] as Map<String, dynamic>? ?? const {},
        ),
        focusRule: FocusRule.fromJson(
          json['focusRule'] as Map<String, dynamic>? ?? const {},
        ),
        bookingConfig: BookingLinkConfig.fromJson(
          json['bookingConfig'] as Map<String, dynamic>? ?? const {},
        ),
      );
    } catch (_) {
      final seeded = SeedData.build();
      await save(seeded);
      return seeded;
    }
  }

  Future<void> save(CalendarStoreSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = <String, dynamic>{
      'calendars': snapshot.calendars.map((e) => e.toJson()).toList(),
      'events': snapshot.events.map((e) => e.toJson()).toList(),
      'preferences': snapshot.preferences.toJson(),
      'focusRule': snapshot.focusRule.toJson(),
      'bookingConfig': snapshot.bookingConfig.toJson(),
    };
    await prefs.setString(_key, jsonEncode(payload));
  }
}
