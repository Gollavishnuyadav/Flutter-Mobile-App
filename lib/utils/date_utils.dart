import 'package:intl/intl.dart';

class AppDateUtils {
  static DateTime? parseSharePointDate(String dateStr) {
    if (dateStr.isEmpty) return null;
    
    // Try ISO 8601 (2026-03-24T17:36:49Z)
    try {
      return DateTime.parse(dateStr);
    } catch (_) {}

    // Try MM/dd/yyyy (07/01/2026)
    try {
      return DateFormat('MM/dd/yyyy').parse(dateStr);
    } catch (_) {}

    // Try dd/MM/yyyy
    try {
      return DateFormat('dd/MM/yyyy').parse(dateStr);
    } catch (_) {}

    return null;
  }
}
