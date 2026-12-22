class BookingLinkConfig {
  const BookingLinkConfig({
    this.slug = 'calendarcraft-demo',
    this.hostName = 'CalendarCraft Host',
    this.title = 'Book time with me',
    this.allowedDurationsMinutes = const <int>[15, 30, 45, 60],
    this.daysAhead = 14,
    this.maxPerDay = 4,
    this.requireBuffer = true,
  });

  final String slug;
  final String hostName;
  final String title;
  final List<int> allowedDurationsMinutes;
  final int daysAhead;
  final int maxPerDay;
  final bool requireBuffer;

  String get publicUrl => 'https://calendarcraft.app/book/$slug';

  BookingLinkConfig copyWith({
    String? slug,
    String? hostName,
    String? title,
    List<int>? allowedDurationsMinutes,
    int? daysAhead,
    int? maxPerDay,
    bool? requireBuffer,
  }) {
    return BookingLinkConfig(
      slug: slug ?? this.slug,
      hostName: hostName ?? this.hostName,
      title: title ?? this.title,
      allowedDurationsMinutes:
          allowedDurationsMinutes ?? this.allowedDurationsMinutes,
      daysAhead: daysAhead ?? this.daysAhead,
      maxPerDay: maxPerDay ?? this.maxPerDay,
      requireBuffer: requireBuffer ?? this.requireBuffer,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'slug': slug,
        'hostName': hostName,
        'title': title,
        'allowedDurationsMinutes': allowedDurationsMinutes,
        'daysAhead': daysAhead,
        'maxPerDay': maxPerDay,
        'requireBuffer': requireBuffer,
      };

  factory BookingLinkConfig.fromJson(Map<String, dynamic> json) {
    return BookingLinkConfig(
      slug: json['slug'] as String? ?? 'calendarcraft-demo',
      hostName: json['hostName'] as String? ?? 'CalendarCraft Host',
      title: json['title'] as String? ?? 'Book time with me',
      allowedDurationsMinutes:
          (json['allowedDurationsMinutes'] as List<dynamic>? ?? const [15, 30, 45, 60])
              .map((e) => (e as num).toInt())
              .toList(),
      daysAhead: (json['daysAhead'] as num?)?.toInt() ?? 14,
      maxPerDay: (json['maxPerDay'] as num?)?.toInt() ?? 4,
      requireBuffer: json['requireBuffer'] as bool? ?? true,
    );
  }
}
