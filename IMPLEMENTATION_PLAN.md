# CalendarCraft — Implementation Plan

## 1. Goal

**App Name:** `CalendarCraft`  
**Package ID (proposed):** `com.example.calendarcraft`  
**Working Folder:** `Source-Code/` (Flutter project for Android & Web/Chrome)

Restated from the project statement and outcome:
> Build a smart, offline-first scheduling assistant in Flutter that merges multiple color-coded calendars into a single unified view, prevents double bookings with real-time conflict detection, finds free slots and ranks ideal meeting times using user preferences, automatically blocks protected focus time in open gaps, and generates a shareable booking link with an interactive invitee booking preview so scheduling is effortless.

**Definition of Done:**
- All calendars appear in one unified view with toggleable filters and zero unwarned double bookings.
- Users can discover and schedule ideal free slots based on working hours, preferred windows, and buffers.
- Focus time is automatically generated into free gaps and tracked against daily/weekly goals.
- A booking link can be customized, copied/shared, and previewed end-to-end by picking an open slot that saves directly into the unified calendar.

---

## 2. Screens & Navigation

### Bottom Navigation Bar (4 Tabs — Material 3 `NavigationBar`)
1. **Unified** (`Icons.calendar_month`) — Merged multi-calendar Day / Week / Agenda view with calendar filter chips, conflict indicators, and quick-add FAB.
2. **Slots** (`Icons.auto_awesome`) — Smart free-slot finder showing ranked ideal meeting times for a chosen date range and duration with one-tap scheduling.
3. **Focus** (`Icons.shield_outlined`) — Automatic focus-time rules, daily/weekly focus progress, one-tap auto-blocking trigger, and scheduled focus block list.
4. **Booking** (`Icons.link`) — Shareable booking link configuration (slug, allowed durations, buffers, availability window), copy/share link controls, and entry to the invitee preview.

### Secondary / Modal Screens
- **Event Editor** (modal / pushed) — Create or edit an event across any calendar with live overlap detection and instant alternative free-slot suggestions.
- **Calendars Manager** (pushed from Unified app bar) — Add, rename, recolor, toggle visibility, and delete calendars.
- **Invitee Booking Preview** (pushed from Booking tab) — Interactive simulation of opening the booking link: pick date, choose available slot (respecting events, focus blocks, and buffers), enter guest details, and confirm booking.
- **Preferences & Theme** (pushed from app bar settings) — Working hours, preferred meeting windows, buffer minutes, avoid-back-to-back toggle, and Light / Dark / System theme selector.

---

## 3. Data Model & Offline-First Persistence

No login is required. All data lives locally on-device (Android and Chrome/Web) behind an abstract `LocalStorageRepository` backed by `shared_preferences` storing JSON-serialized collections. On first run, deterministic sample calendars and events anchored relative to `DateTime.now()` are seeded so the app is immediately useful.

### Core Models (Pure Dart + `toJson` / `fromJson`)
- **`CalendarAccount`**: `id`, `name`, `colorHex`, `isVisible`, `isPrimary`, `sourceLabel`
- **`CalendarEvent`**: `id`, `calendarId`, `title`, `description`, `startTime`, `endTime`, `type` (`meeting | personal | focus | booked`), `location`, `inviteeName?`, `isProtected`
- **`SchedulingPreferences`**: `workStartMinute`, `workEndMinute`, `preferredMeetingStartMinute`, `preferredMeetingEndMinute`, `bufferMinutes`, `avoidBackToBack`, `defaultDurationMinutes`, `themeMode`
- **`FocusRule`**: `enabled`, `dailyGoalMinutes`, `minBlockMinutes`, `preferredStartMinute`, `preferredEndMinute`, `protectFromBooking`, `activeWeekdays`
- **`BookingLinkConfig`**: `slug`, `hostName`, `title`, `allowedDurationsMinutes`, `daysAhead`, `maxPerDay`, `requireBuffer`
- **`SlotSuggestion`** *(computed)*: `startTime`, `endTime`, `score` (0–100), `reasons`
- **`ConflictInfo`** *(computed)*: `hasConflict`, `overlappingEvents`, `suggestedAlternatives`

### Core Scheduling Services (Pure Dart, Unit-Tested)
- **`ConflictDetector`**: Detects exact and buffer-adjusted overlaps across active calendars and returns conflicting events plus next available alternatives.
- **`SlotFinderService`**: Scans merged calendar timelines inside working hours, filters out busy/protected blocks and buffer violations, scores candidate slots against user preferences (preferred window, avoiding back-to-back, spacing), and returns ranked `SlotSuggestion` items.
- **`FocusBlockerService`**: Finds open gaps matching `FocusRule` constraints and auto-generates protected `focus` blocks up to the daily goal without colliding with existing events.
- **`BookingService`**: Produces the booking link URI/display URL, computes invitee-bookable slots honoring `BookingLinkConfig` + protected focus blocks + `maxPerDay`, and commits a confirmed booking into the primary calendar.

---

## 4. Theme & `lib/` File Structure

### Material 3 Theme
- `useMaterial3: true` with both **Light** and **Dark** themes generated from `ColorScheme.fromSeed(seedColor: Color(0xFF2563EB))`.
- Semantic tokens for calendar colors, teal/emerald focus-block accents, and amber/coral conflict alerts.
- State management: lightweight `ChangeNotifier` (`CalendarController`) with zero heavy external dependencies.

### Target Folder Structure (`Source-Code/lib/`)
```text
Source-Code/
  lib/
    main.dart                              # Entry point & async repository bootstrap
    app.dart                               # MaterialApp, theme mode, NavigationBar shell
    core/
      theme/
        app_colors.dart                    # Calendar palette & semantic status tokens
        app_theme.dart                     # Material 3 light & dark ThemeData
      utils/
        date_time_utils.dart               # Day boundaries, minute offsets, formatting
        id_generator.dart                  # Lightweight unique local IDs
    models/
      calendar_account.dart
      calendar_event.dart
      scheduling_preferences.dart
      focus_rule.dart
      booking_link_config.dart
      slot_suggestion.dart
      conflict_info.dart
    data/
      local_storage_repository.dart        # Persistence interface + SharedPreferences impl
      seed_data.dart                       # Initial sample calendars & conflict-free events
    services/
      conflict_detector.dart               # Double-booking detection & alternatives
      slot_finder_service.dart             # Free-slot discovery & preference scoring
      focus_blocker_service.dart           # Automatic focus-time block generator
      booking_service.dart                 # Booking link generation & invitee booking logic
    state/
      calendar_controller.dart             # App state, CRUD, persistence sync, notifications
    widgets/
      calendar_filter_chips.dart           # Toggleable multi-calendar chips
      conflict_banner.dart                 # Double-booking alert + quick-pick alternatives
      event_card.dart                      # Color-coded timeline/agenda event tile
      focus_progress_card.dart             # Daily/weekly focus goal progress indicator
      slot_suggestion_card.dart            # Ranked ideal slot card with Schedule CTA
      empty_state.dart                     # Friendly reusable empty view
    screens/
      unified_calendar_screen.dart         # Tab 1: Merged Day/Week/Agenda view
      calendars_manager_screen.dart        # Add/edit/color/toggle calendars
      event_editor_screen.dart             # Add/edit event with conflict guard
      free_slots_screen.dart               # Tab 2: Free-slot finder & ideal times
      focus_blocks_screen.dart             # Tab 3: Auto focus rules & blocks
      booking_link_screen.dart             # Tab 4: Booking link setup & share/copy
      invitee_booking_preview_screen.dart  # End-to-end invitee slot picker preview
      preferences_screen.dart              # Working hours, buffers & theme toggle
  test/
    services/
      conflict_detector_test.dart
      slot_finder_service_test.dart
      focus_blocker_service_test.dart
      booking_service_test.dart
    models/
      serialization_test.dart
    widget_test.dart
```

---

## 5. Milestones, Screenshots & Verification

| Milestone | Scope / Deliverable | Screenshot | Verification |
| :--- | :--- | :--- | :--- |
| **M1** | Flutter scaffold (`android,web`), Material 3 light/dark theme, 4-tab `NavigationBar` shell with placeholder tabs | `assets/screenshots/01-shell-navigation.png` | `flutter analyze`, `flutter test` |
| **M2** | Pure Dart models + JSON serialization, `LocalStorageRepository` (`shared_preferences`), `seed_data.dart`, `CalendarController`, and unit tests for serialization | `assets/screenshots/02-unified-calendar.png` | `flutter analyze`, `flutter test` |
| **M3** | Unified Day/Week/Agenda view, `CalendarsManagerScreen`, `EventEditorScreen` with live `ConflictDetector` preventing double bookings + unit tests | `assets/screenshots/03-event-editor-conflict.png` | `flutter analyze`, `flutter test` |
| **M4** | `SlotFinderService`, `FreeSlotsScreen` with duration/date filters, preference-scored ideal time suggestions, one-tap scheduling + unit tests | `assets/screenshots/04-free-slots.png` | `flutter analyze`, `flutter test` |
| **M5** | `FocusBlockerService`, `FocusBlocksScreen` with configurable rules, auto-block generator, protected focus blocks, progress tracking + unit tests | `assets/screenshots/05-focus-blocks.png` | `flutter analyze`, `flutter test` |
| **M6** | `BookingService`, `BookingLinkScreen` (copy/share link), `InviteeBookingPreviewScreen` (book open slot end-to-end), `PreferencesScreen` (theme toggle, working hours, buffers) + final polish & widget tests | `assets/screenshots/06-booking-link-dark.png` | `flutter analyze`, `flutter test` |

*Each milestone checkpoint produces 2 commits via `commit-progression-changelog-builder`: the primary feature commit and a separate `docs(changelog): record progression for <hash>` commit with the screenshot referenced.*

---

## 6. Risks & Open Questions

1. **Missing CLI Tools (Blocker for Step 3+):** `flutter`, `adb`, and `opencode` CLI are currently **not installed / not on `PATH`** on this machine. Flutter SDK must be installed and added to `PATH` before `flutter create`, `flutter analyze`, `flutter test`, Chrome screenshot capture, or APK/AAB builds can run.
2. **Nested Git Repository Structure:** The workspace root `c:\Users\DELL\Desktop\mobile-application` is a Git repo (`master`, remote `25BCS043.git`, 0 commits) containing `.agents/skills.json` and the nested `test-application/` repo (`main`, remote `Common-Template.git`). Please confirm whether we should flatten `test-application/` into `25BCS043.git` or commit inside `test-application/`.
3. **Offline-First Multi-Calendar & Booking Link Scope:** Real Google/Outlook OAuth sync and a publicly hosted booking URL require backend servers, OAuth client IDs, and API credentials. This build implements them offline-first with local multi-calendar accounts, a shareable/copyable booking URL format (`https://calendarcraft.app/book/<slug>`), and a full in-app **Invitee Booking Preview** that books directly into the local calendar. Cloud sync can later swap into the repository layer.
4. **Package ID & Template Path:** Confirm whether `com.example.calendarcraft` is fine (or specify your preferred `--org`). The `Template:` field was left as a placeholder and is assumed to be `c:\Users\DELL\Desktop\mobile-application\test-application`.
5. **Keylogger Status (Windows):** `setup/keylogger/Windows/klog_main.cpp` is source-only until compiled with Visual Studio C++ Build Tools. If unbuilt during a checkpoint, the changelog Keylogger Report will honestly state no log was recorded.
6. **Commit Checkpoint Cadence:** Achieving 20+ commits naturally follows the 10 checkpoints (Steps 1, 2, 3, M1–M6, Step 5) × 2 commits each — with zero empty/padded commits. If any milestone grows large, it will be split cleanly into two functional commits.
