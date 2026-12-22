import 'package:flutter/material.dart';

import '../core/utils/date_time_utils.dart';
import '../state/calendar_controller.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key, required this.controller});
  final CalendarController controller;

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final p = c.preferences;
        return Scaffold(
          appBar: AppBar(title: const Text('Preferences')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Scheduling preferences', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    _MinutesTile(
                      label: 'Work day starts',
                      value: p.workStartMinute,
                      onChanged: (v) => c.updatePreferences(p.copyWith(workStartMinute: v)),
                    ),
                    _MinutesTile(
                      label: 'Work day ends',
                      value: p.workEndMinute,
                      onChanged: (v) => c.updatePreferences(p.copyWith(workEndMinute: v)),
                    ),
                    _MinutesTile(
                      label: 'Preferred meeting start',
                      value: p.preferredMeetingStartMinute,
                      onChanged: (v) => c.updatePreferences(p.copyWith(preferredMeetingStartMinute: v)),
                    ),
                    _MinutesTile(
                      label: 'Preferred meeting end',
                      value: p.preferredMeetingEndMinute,
                      onChanged: (v) => c.updatePreferences(p.copyWith(preferredMeetingEndMinute: v)),
                    ),
                    ListTile(
                      title: const Text('Buffer between meetings'),
                      subtitle: Text('${p.bufferMinutes} minutes'),
                      trailing: DropdownButton<int>(
                        value: p.bufferMinutes,
                        items: const [0, 5, 10, 15, 30].map((m) => DropdownMenuItem(value: m, child: Text('$m min'))).toList(),
                        onChanged: (v) => c.updatePreferences(p.copyWith(bufferMinutes: v ?? p.bufferMinutes)),
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Avoid back-to-back meetings'),
                      subtitle: const Text('Prefer slots with breathing room'),
                      value: p.avoidBackToBack,
                      onChanged: (v) => c.updatePreferences(p.copyWith(avoidBackToBack: v)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Appearance', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.system,
                      groupValue: p.themeMode,
                      title: const Text('System theme'),
                      onChanged: (v) => c.updatePreferences(p.copyWith(themeMode: v)),
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.light,
                      groupValue: p.themeMode,
                      title: const Text('Light'),
                      onChanged: (v) => c.updatePreferences(p.copyWith(themeMode: v)),
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.dark,
                      groupValue: p.themeMode,
                      title: const Text('Dark'),
                      onChanged: (v) => c.updatePreferences(p.copyWith(themeMode: v)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  await c.resetDemoData();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo data reset.')));
                },
                icon: const Icon(Icons.restore),
                label: const Text('Reset demo data'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MinutesTile extends StatelessWidget {
  const _MinutesTile({required this.label, required this.value, required this.onChanged});
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      subtitle: Text(DateTimeUtils.formatMinutes(value)),
      trailing: const Icon(Icons.schedule),
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: value ~/ 60, minute: value % 60));
        if (picked != null) onChanged(picked.hour * 60 + picked.minute);
      },
    );
  }
}
