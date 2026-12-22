class FocusRule {
  const FocusRule({
    this.enabled = true,
    this.dailyGoalMinutes = 120,
    this.minBlockMinutes = 45,
    this.preferredStartMinute = 9 * 60,
    this.preferredEndMinute = 15 * 60,
    this.protectFromBooking = true,
    this.activeWeekdays = const <int>[1, 2, 3, 4, 5],
  });

  final bool enabled;
  final int dailyGoalMinutes;
  final int minBlockMinutes;
  final int preferredStartMinute;
  final int preferredEndMinute;
  final bool protectFromBooking;
  final List<int> activeWeekdays;

  FocusRule copyWith({
    bool? enabled,
    int? dailyGoalMinutes,
    int? minBlockMinutes,
    int? preferredStartMinute,
    int? preferredEndMinute,
    bool? protectFromBooking,
    List<int>? activeWeekdays,
  }) {
    return FocusRule(
      enabled: enabled ?? this.enabled,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      minBlockMinutes: minBlockMinutes ?? this.minBlockMinutes,
      preferredStartMinute: preferredStartMinute ?? this.preferredStartMinute,
      preferredEndMinute: preferredEndMinute ?? this.preferredEndMinute,
      protectFromBooking: protectFromBooking ?? this.protectFromBooking,
      activeWeekdays: activeWeekdays ?? this.activeWeekdays,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'enabled': enabled,
        'dailyGoalMinutes': dailyGoalMinutes,
        'minBlockMinutes': minBlockMinutes,
        'preferredStartMinute': preferredStartMinute,
        'preferredEndMinute': preferredEndMinute,
        'protectFromBooking': protectFromBooking,
        'activeWeekdays': activeWeekdays,
      };

  factory FocusRule.fromJson(Map<String, dynamic> json) {
    return FocusRule(
      enabled: json['enabled'] as bool? ?? true,
      dailyGoalMinutes: (json['dailyGoalMinutes'] as num?)?.toInt() ?? 120,
      minBlockMinutes: (json['minBlockMinutes'] as num?)?.toInt() ?? 45,
      preferredStartMinute:
          (json['preferredStartMinute'] as num?)?.toInt() ?? 9 * 60,
      preferredEndMinute: (json['preferredEndMinute'] as num?)?.toInt() ?? 15 * 60,
      protectFromBooking: json['protectFromBooking'] as bool? ?? true,
      activeWeekdays: (json['activeWeekdays'] as List<dynamic>? ?? const [1, 2, 3, 4, 5])
          .map((e) => (e as num).toInt())
          .toList(),
    );
  }
}
