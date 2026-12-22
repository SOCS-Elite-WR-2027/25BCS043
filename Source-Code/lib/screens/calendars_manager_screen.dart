import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/calendar_account.dart';
import '../state/calendar_controller.dart';

class CalendarsManagerScreen extends StatefulWidget {
  const CalendarsManagerScreen({super.key, required this.controller});
  final CalendarController controller;

  @override
  State<CalendarsManagerScreen> createState() => _CalendarsManagerScreenState();
}

class _CalendarsManagerScreenState extends State<CalendarsManagerScreen> {
  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Manage calendars')),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showEditor(),
            child: const Icon(Icons.add),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Toggle which calendars appear in your unified view.'),
              const SizedBox(height: 12),
              for (final cal in c.calendars)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: AppColors.fromHex(cal.colorHex)),
                    title: Text(cal.name),
                    subtitle: Text('${cal.sourceLabel}${cal.isPrimary ? ' • Primary' : ''}'),
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        Switch(value: cal.isVisible, onChanged: (_) => c.toggleCalendar(cal.id)),
                        IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _showEditor(existing: cal)),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: c.calendars.length <= 1 ? null : () => c.deleteCalendar(cal.id),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showEditor({CalendarAccount? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    String color = existing?.colorHex ?? '#2563EB';
    final colors = ['#2563EB', '#9333EA', '#EA580C', '#0891B2', '#0D9488', '#DC2626'];
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Add calendar' : 'Edit calendar'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Calendar name')),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final hex in colors)
                    GestureDetector(
                      onTap: () => setLocal(() => color = hex),
                      child: CircleAvatar(
                        backgroundColor: AppColors.fromHex(hex),
                        child: color == hex ? const Icon(Icons.check, color: Colors.white) : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (result != true) return;
    final name = nameCtrl.text.trim().isEmpty ? 'Calendar' : nameCtrl.text.trim();
    if (existing == null) {
      await widget.controller.addCalendar(name, color);
    } else {
      await widget.controller.updateCalendar(existing.copyWith(name: name, colorHex: color));
    }
  }
}
