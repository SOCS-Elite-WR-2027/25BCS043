import 'package:intl/intl.dart';

abstract final class DateTimeUtils {
  static final DateFormat dayLabel = DateFormat('EEE, d MMM');
  static final DateFormat shortDay = DateFormat('EEE d');
  static final DateFormat monthDay = DateFormat('MMM d');
  static final DateFormat time = DateFormat('h:mm a');
  static final DateFormat dateTime = DateFormat('EEE, MMM d • h:mm a');

  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime withMinutes(DateTime day, int minutesFromMidnight) {
    final base = dateOnly(day);
    return base.add(Duration(minutes: minutesFromMidnight));
  }

  static int minutesOfDay(DateTime value) => value.hour * 60 + value.minute;

  static String formatMinutes(int minutesFromMidnight) {
    final h = (minutesFromMidnight ~/ 60) % 24;
    final m = minutesFromMidnight % 60;
    final suffix = h >= 12 ? 'PM' : 'AM';
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    final mm = m.toString().padLeft(2, '0');
    return '$hour12:$mm $suffix';
  }

  static String formatRange(DateTime start, DateTime end) =>
      '${time.format(start)} - ${time.format(end)}';

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static List<DateTime> daysAround(DateTime anchor, {int before = 3, int after = 10}) {
    final base = dateOnly(anchor);
    return List<DateTime>.generate(
      before + after + 1,
      (i) => base.add(Duration(days: i - before)),
    );
  }

  static String weekdayName(int weekday) {
    const names = <int, String>{
      DateTime.monday: 'Mon',
      DateTime.tuesday: 'Tue',
      DateTime.wednesday: 'Wed',
      DateTime.thursday: 'Thu',
      DateTime.friday: 'Fri',
      DateTime.saturday: 'Sat',
      DateTime.sunday: 'Sun',
    };
    return names[weekday] ?? 'Day';
  }
}
