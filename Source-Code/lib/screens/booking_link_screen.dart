import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/utils/date_time_utils.dart';
import '../state/calendar_controller.dart';
import 'invitee_booking_preview_screen.dart';

class BookingLinkScreen extends StatefulWidget {
  const BookingLinkScreen({super.key, required this.controller});
  final CalendarController controller;

  @override
  State<BookingLinkScreen> createState() => _BookingLinkScreenState();
}

class _BookingLinkScreenState extends State<BookingLinkScreen> {
  late TextEditingController _slug;
  late TextEditingController _host;
  late TextEditingController _title;
  late Set<int> _durations;
  late int _daysAhead;
  late int _maxPerDay;
  late bool _requireBuffer;

  @override
  void initState() {
    super.initState();
    final cfg = widget.controller.bookingConfig;
    _slug = TextEditingController(text: cfg.slug);
    _host = TextEditingController(text: cfg.hostName);
    _title = TextEditingController(text: cfg.title);
    _durations = cfg.allowedDurationsMinutes.toSet();
    _daysAhead = cfg.daysAhead;
    _maxPerDay = cfg.maxPerDay;
    _requireBuffer = cfg.requireBuffer;
  }

  @override
  void dispose() {
    _slug.dispose();
    _host.dispose();
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final url = 'https://calendarcraft.app/book/${_slug.text.trim().isEmpty ? "your-name" : _slug.text.trim()}';
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Share your booking link', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Invitees only see open slots. Busy events, protected focus blocks, and buffers are hidden automatically.'),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your link', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    SelectableText(url, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: url));
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking link copied.')));
                            },
                            icon: const Icon(Icons.copy),
                            label: const Text('Copy link'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => InviteeBookingPreviewScreen(controller: c)));
                            },
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Preview'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Booking settings', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    TextField(controller: _host, decoration: const InputDecoration(labelText: 'Host name')),
                    const SizedBox(height: 12),
                    TextField(controller: _title, decoration: const InputDecoration(labelText: 'Booking title')),
                    const SizedBox(height: 12),
                    TextField(controller: _slug, decoration: const InputDecoration(labelText: 'Link slug (name)')),
                    const SizedBox(height: 12),
                    const Text('Allowed durations'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final d in [15, 30, 45, 60])
                          FilterChip(
                            label: Text('$d min'),
                            selected: _durations.contains(d),
                            onSelected: (v) => setState(() {
                              if (v) {
                                _durations.add(d);
                              } else if (_durations.length > 1) {
                                _durations.remove(d);
                              }
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: Text('Days ahead: $_daysAhead')),
                        DropdownButton<int>(
                          value: _daysAhead,
                          items: const [7, 14, 30].map((d) => DropdownMenuItem(value: d, child: Text('$d days'))).toList(),
                          onChanged: (v) => setState(() => _daysAhead = v ?? _daysAhead),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: Text('Max bookings per day: $_maxPerDay')),
                        DropdownButton<int>(
                          value: _maxPerDay,
                          items: const [2, 4, 6, 8].map((d) => DropdownMenuItem(value: d, child: Text('$d'))).toList(),
                          onChanged: (v) => setState(() => _maxPerDay = v ?? _maxPerDay),
                        ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Require buffer around bookings'),
                      value: _requireBuffer,
                      onChanged: (v) => setState(() => _requireBuffer = v),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () async {
                        final next = c.bookingConfig.copyWith(
                          slug: _slug.text.trim().isEmpty ? 'calendarcraft-demo' : _slug.text.trim().toLowerCase().replaceAll(' ', '-'),
                          hostName: _host.text.trim().isEmpty ? 'CalendarCraft Host' : _host.text.trim(),
                          title: _title.text.trim().isEmpty ? 'Book time with me' : _title.text.trim(),
                          allowedDurationsMinutes: _durations.toList()..sort(),
                          daysAhead: _daysAhead,
                          maxPerDay: _maxPerDay,
                          requireBuffer: _requireBuffer,
                        );
                        await c.updateBookingConfig(next);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking settings saved.')));
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save settings'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('How it works'),
                subtitle: Text('Guests pick from available openings only. Working hours: ${DateTimeUtils.formatMinutes(c.preferences.workStartMinute)} - ${DateTimeUtils.formatMinutes(c.preferences.workEndMinute)}.'),
              ),
            ),
          ],
        );
      },
    );
  }
}
