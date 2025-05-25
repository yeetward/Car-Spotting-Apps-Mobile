// lib/utils/date_utils.dart
class DateUtils {
  static String formatDate(DateTime? date) {
    if (date == null) return 'Unknown date';
    return '${date.day}/${date.month}/${date.year}';
  }
}