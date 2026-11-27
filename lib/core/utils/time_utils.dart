import 'package:intl/intl.dart';

class TimeUtils {
  static String formatClockTime(DateTime time) {
    return DateFormat('h:mm a').format(time);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('d MMM yyyy').format(date);
  }

  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  static String formatEtaMinutes(int minutes) {
    if (minutes <= 0) return 'At stop';
    if (minutes == 1) return '1 min';
    return '$minutes min';
  }
}
