/// Formats timestamps and date dividers for chat messages.
class DateFormatter {
  DateFormatter._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// Returns a compact 12-hour clock time like `10:42 AM`.
  static String formatTime(DateTime dateTime) {
    final hour24 = dateTime.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  /// Returns a human-readable day label like `Today`, `Yesterday`, or `Monday, Dec 29`.
  static String formatDayDivider(DateTime dateTime, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final messageDay = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final diffDays = today.difference(messageDay).inDays;

    if (diffDays == 0) return 'Today';
    if (diffDays == 1) return 'Yesterday';

    final weekday = _weekdays[dateTime.weekday - 1];
    final month = _months[dateTime.month - 1];
    return '$weekday, $month ${dateTime.day}';
  }

  /// Returns true when two timestamps fall on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
