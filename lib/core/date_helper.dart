import 'package:intl/intl.dart';

class DateHelper {
  static String format(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} hours ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';

    return DateFormat('MMM dd, HH:mm').format(dateTime);
  }

  static String toStorage(DateTime dateTime) {
    return dateTime.toIso8601String();
  }

  static DateTime fromStorage(String dateTimeStr) {
    return DateTime.parse(dateTimeStr);
  }
}
