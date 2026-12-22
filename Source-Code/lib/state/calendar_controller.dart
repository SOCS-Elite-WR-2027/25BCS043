import 'package:flutter/material.dart';

import '../core/utils/date_time_utils.dart';
import '../core/utils/id_generator.dart';
import '../data/local_storage_repository.dart';
import '../data/seed_data.dart';
import '../models/booking_link_config.dart';
import '../models/calendar_account.dart';
import '../models/calendar_event.dart';
import '../models/conflict_info.dart';
import '../models/focus_rule.dart';
import '../models/scheduling_preferences.dart';
import '../models/slot_suggestion.dart';
import '../services/booking_service.dart';
import '../services/conflict_detector.dart';
import '../services/focus_blocker_service.dart';
import '../services/slot_finder_service.dart';

class CalendarController extends ChangeNotifier {
  CalendarController(this._repository);

  final LocalStorageRepository _repository;
  final ConflictDetector _conflictDetector = const ConflictDetector();
  final SlotFinderService _slotFinder = const SlotFinderService();
  final FocusBlockerService _focusBlocker = const FocusBlockerService();
  final BookingService _bookingService = const BookingService();

  bool _loaded = false;
  bool get isLoaded => _loaded;

  List<CalendarAccount> _calendars = const [];
  List<CalendarEvent> _events = const [];
  SchedulingPreferences _preferences = const SchedulingPreferences();
  FocusRule _focusRule = const FocusRule();
  BookingLinkConfig _bookingConfig = const BookingLinkConfig();
  DateTime _selectedDay = DateTimeUtils.dateOnly(DateTime.now());

  List<CalendarAccount> get calendars => List.unmodifiable(_calendars);
  List<CalendarEvent> get events => List.unmodifiable(_events);
  SchedulingPreferences get preferences => _preferences;
  FocusRule get focusRule => _focusRule;
  BookingLinkConfig get bookingConfig => _bookingConfig;
  DateTime get selectedDay => _selectedDay;

  List<CalendarAccount> get visibleCalendars =>
      _calendars.where((c) => c.isVisible).toList();
  List<String> get activeCalendarIds =>
      visibleCalendars.map((c) => c.id).toList();

  CalendarAccount get primaryCalendar => _calendars.firstWhere(
        (c) => c.isPrimary,
        orElse: () => _calendars.isNotEmpty
            ? _calendars.first
            : const CalendarAccount(
                id: 'cal_work',
                name: 'Work',
                colorHex: '#2563EB',
                isVisible: true,
                isPrimary: true,
                sourceLabel: 'Local',
              ),
      );

  CalendarAccount calendarById(String id) => _calendars.firstWhere(
        (c) => c.id == id,
        orElse: () => primaryCalendar,
      );

  Future<void> load() async {
    final snapshot = await _repository.load();
    _calendars = snapshot.calendars;
    _events = snapshot.events;
    _preferences = snapshot.preferences;
    _focusRule = snapshot.focusRule;
    _bookingConfig = snapshot.bookingConfig;
    _selectedDay = DateTimeUtils.dateOnly(DateTime.now());
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await _repository.save(CalendarStoreSnapshot(
      calendars: _calendars,
      events: _events,
      preferences: _preferences,
      focusRule: _focusRule,
      bookingConfig: _bookingConfig,
    ));
  }

  void setSelectedDay(DateTime day) {
    _selectedDay = DateTimeUtils.dateOnly(day);
    notifyListeners();
  }

  List<CalendarEvent> eventsForDay(DateTime day, {bool onlyVisible = true}) {
    final ids = onlyVisible ? activeCalendarIds.toSet() : _calendars.map((c) => c.id).toSet();
    final list = _events
        .where((e) => ids.contains(e.calendarId) && DateTimeUtils.sameDay(e.startTime, day))
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  List<CalendarEvent> eventsForWeek(DateTime day) {
    final start = DateTimeUtils.dateOnly(day).subtract(Duration(days: day.weekday - 1));
    final end = start.add(const Duration(days: 7));
    final ids = activeCalendarIds.toSet();
    final list = _events
        .where((e) => ids.contains(e.calendarId) && !e.startTime.isBefore(start) && e.startTime.isBefore(end))
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  List<CalendarEvent> upcomingEvents({int limit = 20}) {
    final now = DateTime.now().subtract(const Duration(hours: 1));
    final ids = activeCalendarIds.toSet();
    final list = _events.where((e) => ids.contains(e.calendarId) && e.endTime.isAfter(now)).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return list.take(limit).toList();
  }

  ConflictInfo checkConflict({
    required DateTime start,
    required DateTime end,
    String? ignoreEventId,
    bool useBuffer = true,
  }) {
    return _conflictDetector.evaluate(
      start: start,
      end: end,
      existingEvents: _events,
      activeCalendarIds: activeCalendarIds,
      ignoreEventId: ignoreEventId,
      bufferMinutes: useBuffer && _preferences.avoidBackToBack ? _preferences.bufferMinutes : 0,
    );
  }

  Future<bool> saveEvent(CalendarEvent event, {String? existingId}) async {
    final conflict = checkConflict(
      start: event.startTime,
      end: event.endTime,
      ignoreEventId: existingId,
    );
    if (conflict.hasConflict) return false;

    if (existingId != null) {
      _events = _events.map((e) => e.id == existingId ? event.copyWith(id: existingId) : e).toList();
    } else {
      _events = [..._events, event];
    }
    await _persist();
    notifyListeners();
    return true;
  }

  Future<void> deleteEvent(String id) async {
    _events = _events.where((e) => e.id != id).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> toggleCalendar(String id) async {
    _calendars = _calendars
        .map((c) => c.id == id ? c.copyWith(isVisible: !c.isVisible) : c)
        .toList();
    if (visibleCalendars.isEmpty && _calendars.isNotEmpty) {
      _calendars = _calendars
          .map((c) => c.id == _calendars.first.id ? c.copyWith(isVisible: true) : c)
          .toList();
    }
    await _persist();
    notifyListeners();
  }

  Future<void> addCalendar(String name, String colorHex) async {
    final id = IdGenerator.next('cal');
    _calendars = [
      ..._calendars,
      CalendarAccount(
        id: id,
        name: name,
        colorHex: colorHex,
        isVisible: true,
        isPrimary: false,
        sourceLabel: 'Local',
      ),
    ];
    await _persist();
    notifyListeners();
  }

  Future<void> updateCalendar(CalendarAccount updated) async {
    _calendars = _calendars.map((c) => c.id == updated.id ? updated : c).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteCalendar(String id) async {
    if (_calendars.length <= 1) return;
    final removingPrimary = _calendars.any((c) => c.id == id && c.isPrimary);
    _calendars = _calendars.where((c) => c.id != id).toList();
    _events = _events.where((e) => e.calendarId != id).toList();
    if (removingPrimary && _calendars.isNotEmpty) {
      _calendars = [
        _calendars.first.copyWith(isPrimary: true),
        ..._calendars.skip(1),
      ];
    }
    await _persist();
    notifyListeners();
  }

  List<SlotSuggestion> findFreeSlots({
    required DateTime from,
    required int durationMinutes,
    int limit = 12,
  }) {
    return _slotFinder.findSlots(
      events: _events,
      activeCalendarIds: activeCalendarIds,
      from: from,
      to: DateTimeUtils.dateOnly(from).add(const Duration(days: 7)),
      durationMinutes: durationMinutes,
      workStartMinute: _preferences.workStartMinute,
      workEndMinute: _preferences.workEndMinute,
      preferredStartMinute: _preferences.preferredMeetingStartMinute,
      preferredEndMinute: _preferences.preferredMeetingEndMinute,
      bufferMinutes: _preferences.bufferMinutes,
      avoidBackToBack: _preferences.avoidBackToBack,
      limit: limit,
    );
  }

  Future<int> autoBlockFocusForDay(DateTime day) async {
    final focusCalendar = _ensureFocusCalendar();
    final blocks = _focusBlocker.generateBlocks(
      day: day,
      existingEvents: _events,
      activeCalendarIds: activeCalendarIds,
      rule: _focusRule,
      focusCalendarId: focusCalendar.id,
      bufferMinutes: _preferences.bufferMinutes,
    );
    if (blocks.isEmpty) return 0;
    _events = [..._events, ...blocks];
    await _persist();
    notifyListeners();
    return blocks.length;
  }

  CalendarAccount _ensureFocusCalendar() {
    final existing = _calendars.where((c) => c.name.toLowerCase() == 'focus').toList();
    if (existing.isNotEmpty) return existing.first;
    final cal = CalendarAccount(
      id: IdGenerator.next('cal'),
      name: 'Focus',
      colorHex: '#0D9488',
      isVisible: true,
      isPrimary: false,
      sourceLabel: 'Auto',
    );
    _calendars = [..._calendars, cal];
    return cal;
  }

  int focusMinutesForDay(DateTime day) {
    return _events
        .where((e) => e.type == EventType.focus && DateTimeUtils.sameDay(e.startTime, day))
        .fold<int>(0, (sum, e) => sum + e.durationMinutes);
  }

  int focusMinutesForWeek(DateTime day) {
    final start = DateTimeUtils.dateOnly(day).subtract(Duration(days: day.weekday - 1));
    final end = start.add(const Duration(days: 7));
    return _events
        .where((e) => e.type == EventType.focus && !e.startTime.isBefore(start) && e.startTime.isBefore(end))
        .fold<int>(0, (sum, e) => sum + e.durationMinutes);
  }

  Future<void> updateFocusRule(FocusRule rule) async {
    _focusRule = rule;
    await _persist();
    notifyListeners();
  }

  List<SlotSuggestion> bookingSlots({required DateTime from, required int durationMinutes}) {
    return _bookingService.availableBookingSlots(
      config: _bookingConfig,
      preferences: _preferences,
      events: _events,
      activeCalendarIds: _calendars.map((c) => c.id).toList(), // booking respects all calendars
      from: from,
      durationMinutes: durationMinutes,
    );
  }

  Future<bool> bookSlot({
    required DateTime start,
    required int durationMinutes,
    required String guestName,
    String note = '',
  }) async {
    final event = _bookingService.createBooking(
      calendarId: primaryCalendar.id,
      start: start,
      durationMinutes: durationMinutes,
      guestName: guestName,
      note: note,
    );
    final conflict = checkConflict(start: event.startTime, end: event.endTime);
    if (conflict.hasConflict) return false;
    _events = [..._events, event];
    await _persist();
    notifyListeners();
    return true;
  }

  Future<void> updateBookingConfig(BookingLinkConfig config) async {
    _bookingConfig = config;
    await _persist();
    notifyListeners();
  }

  Future<void> updatePreferences(SchedulingPreferences prefs) async {
    _preferences = prefs;
    await _persist();
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    final seeded = SeedData.build();
    _calendars = seeded.calendars;
    _events = seeded.events;
    _preferences = seeded.preferences;
    _focusRule = seeded.focusRule;
    _bookingConfig = seeded.bookingConfig;
    _selectedDay = DateTimeUtils.dateOnly(DateTime.now());
    await _persist();
    notifyListeners();
  }
}
