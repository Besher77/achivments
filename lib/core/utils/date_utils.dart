import 'package:intl/intl.dart';

/// Date utility functions
class DateUtils {
  /// Format date to display string
  static String formatDate(DateTime date, {String? locale}) {
    final formatter = DateFormat.yMMMd(locale ?? 'en');
    return formatter.format(date);
  }
  
  /// Format date to full string
  static String formatDateFull(DateTime date, {String? locale}) {
    final formatter = DateFormat.yMMMMEEEEd(locale ?? 'en');
    return formatter.format(date);
  }
  
  /// Format date to Firestore timestamp format
  static String formatDateForStorage(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
  
  /// Parse date from string
  static DateTime? parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return null;
    }
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }
}
