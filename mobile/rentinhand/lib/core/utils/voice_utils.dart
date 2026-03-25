import 'package:intl/intl.dart';

class VoiceUtils {
  /// Parse Russian date phrases like "завтра", "послезавтра", "25 марта"
  static DateTime? parseRussianDate(String text) {
    final now = DateTime.now();
    final lower = text.toLowerCase();

    if (lower.contains('завтра')) {
      return DateTime(now.year, now.month, now.day + 1);
    }
    if (lower.contains('послезавтра')) {
      return DateTime(now.year, now.month, now.day + 2);
    }

    final months = {
      'январ': 1, 'феврал': 2, 'март': 3, 'апрел': 4,
      'ма': 5, 'июн': 6, 'июл': 7, 'август': 8,
      'сентябр': 9, 'октябр': 10, 'ноябр': 11, 'декабр': 12,
    };

    for (final entry in months.entries) {
      if (lower.contains(entry.key)) {
        final regex = RegExp(r'(\d{1,2})');
        final match = regex.firstMatch(text);
        if (match != null) {
          final day = int.tryParse(match.group(1) ?? '');
          if (day != null) {
            return DateTime(now.year, entry.value, day);
          }
        }
      }
    }

    return null;
  }

  /// Format DateTime to YYYY-MM-DD string
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
}
