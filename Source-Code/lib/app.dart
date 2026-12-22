import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/booking_link_screen.dart';
import 'screens/event_editor_screen.dart';
import 'screens/focus_blocks_screen.dart';
import 'screens/free_slots_screen.dart';
import 'screens/preferences_screen.dart';
import 'screens/unified_calendar_screen.dart';
import 'state/calendar_controller.dart';

/// Root widget: Material 3 themes plus the four-tab navigation shell.
class CalendarCraftApp extends StatelessWidget {
  const CalendarCraftApp({super.key, required this.controller});

  final CalendarController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'CalendarCraft',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: controller.preferences.themeMode,
          home: AppShell(controller: controller),
        );
      },
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final CalendarController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const List<String> _titles = <String>[
    'CalendarCraft',
    'Smart free slots',
    'Focus time',
    'Booking link',
  ];

  static const List<NavigationDestination> _destinations =
      <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month),
      label: 'Unified',
    ),
    NavigationDestination(
      icon: Icon(Icons.auto_awesome_outlined),
      selectedIcon: Icon(Icons.auto_awesome),
      label: 'Slots',
    ),
    NavigationDestination(
      icon: Icon(Icons.shield_outlined),
      selectedIcon: Icon(Icons.shield),
      label: 'Focus',
    ),
    NavigationDestination(
      icon: Icon(Icons.link_outlined),
      selectedIcon: Icon(Icons.link),
      label: 'Booking',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tabs = <Widget>[
      UnifiedCalendarScreen(controller: c),
      FreeSlotsScreen(controller: c),
      FocusBlocksScreen(controller: c),
      BookingLinkScreen(controller: c),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: <Widget>[
          IconButton(
            tooltip: 'Preferences',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PreferencesScreen(controller: c),
                ),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: tabs),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventEditorScreen(
                      controller: c,
                      initialStart: DateTime(
                        c.selectedDay.year,
                        c.selectedDay.month,
                        c.selectedDay.day,
                        DateTime.now().hour + 1,
                      ),
                    ),
                  ),
                );
              },
              tooltip: 'New event',
              icon: const Icon(Icons.add),
              label: const Text('Add event'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() => _selectedIndex = index);
        },
        destinations: _destinations,
      ),
    );
  }
}
