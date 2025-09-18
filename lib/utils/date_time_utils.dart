import 'package:intl/intl.dart';

class DateTimeUtils {
  static String formatDate(int epochMilliseconds) {
    DateTime date = DateTime.fromMillisecondsSinceEpoch(epochMilliseconds);
    return DateFormat('MMM dd, yyyy').format(date);
  }
}
