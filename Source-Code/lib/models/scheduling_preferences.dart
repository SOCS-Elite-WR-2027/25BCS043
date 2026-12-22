import 'package:flutter/material.dart';

class SchedulingPreferences {
  const SchedulingPreferences({
    this.workStartMinute = 9 * 60,
    this.workEndMinute = 17 * 60,
    this.preferredMeetingStartMinute = 10 * 60,
    this.preferredMeetingEndMinute = 16 * 60,
    this.bufferMinutes = 15,
    this.avoidBackToBack = true,
    this.defaultDurationMinutes = 30,
    this.themeMode = ThemeMode.system,
  });

  final int workStartMinute;
  final int workEndMinute;
  final int preferredMeetingStartMinute;
  final int preferredMeetingEndMinute;
  final int bufferMinutes;
  final bool avoidBackToBack;
  final int defaultDurationMinutes;
  final ThemeMode themeMode;

  SchedulingPreferences copyWith({
    int? workStartMinute,
    int? workEndMinute,
    int? preferredMeetingStartMinute,
    int? preferredMeetingEndMinute,
    int? bufferMinutes,
    bool? avoidBackToBack,
    int? defaultDurationMinutes,
    ThemeMode? themeMode,
  }) {
    return SchedulingPreferences(
      workStartMinute: workStartMinute ?? this.workStartMinute,
      workEndMinute: workEndMinute ?? this.workEndMinute,
      preferredMeetingStartMinute:
          preferredMeetingStartMinute ?? this.preferredMeetingStartMinute,
      preferredMeetingEndMinute:
          preferredMeetingEndMinute ?? this.preferredMeetingEndMinute,
      bufferMinutes: bufferMinutes ?? this.bufferMinutes,
      avoidBackToBack: avoidBackToBack ?? this.avoidBackToBack,
      defaultDurationMinutes:
          defaultDurationMinutes ?? this.defaultDurationMinutes,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'workStartMinute': workStartMinute,
        'workEndMinute': workEndMinute,
        'preferredMeetingStartMinute': preferredMeetingStartMinute,
        'preferredMeetingEndMinute': preferredMeetingEndMinute,
        'bufferMinutes': bufferMinutes,
        'avoidBackToBack': avoidBackToBack,
        'defaultDurationMinutes': defaultDurationMinutes,
        'themeMode': themeMode.name,
      };

  factory SchedulingPreferences.fromJson(Map<String, dynamic> json) {
    return SchedulingPreferences(
      workStartMinute: (json['workStartMinute'] as num?)?.toInt() ?? 9 * 60,
      workEndMinute: (json['workEndMinute'] as num?)?.toInt() ?? 17 * 60,
      preferredMeetingStartMinute:
          (json['preferredMeetingStartMinute'] as num?)?.toInt() ?? 10 * 60,
      preferredMeetingEndMinute:
          (json['preferredMeetingEndMinute'] as num?)?.toInt() ?? 16 * 60,
      bufferMinutes: (json['bufferMinutes'] as num?)?.toInt() ?? 15,
      avoidBackToBack: json['avoidBackToBack'] as bool? ?? true,
      defaultDurationMinutes:
          (json['defaultDurationMinutes'] as num?)?.toInt() ?? 30,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
    );
  }
}
