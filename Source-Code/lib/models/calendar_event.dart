enum EventType { meeting, personal, focus, booked }

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.calendarId,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.type,
    this.location = '',
    this.inviteeName,
    this.isProtected = false,
  });

  final String id;
  final String calendarId;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final EventType type;
  final String location;
  final String? inviteeName;
  final bool isProtected;

  int get durationMinutes => endTime.difference(startTime).inMinutes;

  CalendarEvent copyWith({
    String? id,
    String? calendarId,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    EventType? type,
    String? location,
    String? inviteeName,
    bool? isProtected,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      calendarId: calendarId ?? this.calendarId,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      type: type ?? this.type,
      location: location ?? this.location,
      inviteeName: inviteeName ?? this.inviteeName,
      isProtected: isProtected ?? this.isProtected,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'calendarId': calendarId,
        'title': title,
        'description': description,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'type': type.name,
        'location': location,
        'inviteeName': inviteeName,
        'isProtected': isProtected,
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as String? ?? '',
      calendarId: json['calendarId'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled event',
      description: json['description'] as String? ?? '',
      startTime: DateTime.tryParse(json['startTime'] as String? ?? '') ??
          DateTime.now(),
      endTime:
          DateTime.tryParse(json['endTime'] as String? ?? '') ?? DateTime.now(),
      type: EventType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => EventType.meeting,
      ),
      location: json['location'] as String? ?? '',
      inviteeName: json['inviteeName'] as String?,
      isProtected: json['isProtected'] as bool? ?? false,
    );
  }
}
