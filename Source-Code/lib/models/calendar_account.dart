class CalendarAccount {
  const CalendarAccount({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.isVisible,
    required this.isPrimary,
    required this.sourceLabel,
  });

  final String id;
  final String name;
  final String colorHex;
  final bool isVisible;
  final bool isPrimary;
  final String sourceLabel;

  CalendarAccount copyWith({
    String? id,
    String? name,
    String? colorHex,
    bool? isVisible,
    bool? isPrimary,
    String? sourceLabel,
  }) {
    return CalendarAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      isVisible: isVisible ?? this.isVisible,
      isPrimary: isPrimary ?? this.isPrimary,
      sourceLabel: sourceLabel ?? this.sourceLabel,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'colorHex': colorHex,
        'isVisible': isVisible,
        'isPrimary': isPrimary,
        'sourceLabel': sourceLabel,
      };

  factory CalendarAccount.fromJson(Map<String, dynamic> json) {
    return CalendarAccount(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Calendar',
      colorHex: json['colorHex'] as String? ?? '#2563EB',
      isVisible: json['isVisible'] as bool? ?? true,
      isPrimary: json['isPrimary'] as bool? ?? false,
      sourceLabel: json['sourceLabel'] as String? ?? 'Local',
    );
  }
}
