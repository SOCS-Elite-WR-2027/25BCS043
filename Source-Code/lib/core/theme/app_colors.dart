import 'package:flutter/material.dart';

/// Semantic colours shared by the calendar, focus and conflict features.
abstract final class AppColors {
  static const Color seed = Color(0xFF2563EB);
  static const Color focus = Color(0xFF0D9488);
  static const Color conflict = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF16A34A);

  static const Map<String, Color> calendarPalette = <String, Color>{
    'work': Color(0xFF2563EB),
    'personal': Color(0xFF9333EA),
    'family': Color(0xFFEA580C),
    'projects': Color(0xFF0891B2),
  };

  /// Parses a stored `#RRGGBB` value, falling back to the primary seed colour.
  static Color fromHex(String? hex) {
    if (hex == null || hex.isEmpty) return seed;
    final digits = hex.replaceFirst('#', '');
    if (digits.length != 6) return seed;
    final value = int.tryParse(digits, radix: 16);
    return value == null ? seed : Color(value | 0xFF000000);
  }

  /// Rotates through a stable colour when a new calendar is created.
  static Color forIndex(int index) {
    final values = calendarPalette.values.toList(growable: false);
    return values[index % values.length];
  }
}
