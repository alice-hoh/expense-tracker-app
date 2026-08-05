import 'package:intl/intl.dart';

class AppFormatters {
  static String currencySymbol = '\$';

  static String currency(double value) {
    final format = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: 2,
    );
    return format.format(value);
  }

  static String currencyCompact(double value) {
    final format = NumberFormat.compactCurrency(
      symbol: currencySymbol,
      decimalDigits: 1,
    );
    return format.format(value);
  }

  static String fullDate(DateTime date) => DateFormat('MMM d, yyyy').format(date);

  static String shortDate(DateTime date) => DateFormat('MMM d').format(date);

  static String monthYear(DateTime date) => DateFormat('MMMM yyyy').format(date);

  static String weekday(DateTime date) => DateFormat('EEEE').format(date);

  static String relativeDay(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff > 1 && diff < 7) return weekday(date);
    return fullDate(date);
  }
}
