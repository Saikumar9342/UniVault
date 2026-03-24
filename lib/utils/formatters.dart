import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final _currencyFull = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
  static final _dateShort  = DateFormat('dd MMM yyyy');
  static final _dateMedium = DateFormat('dd MMM yyyy, hh:mm a');
  static final _monthYear  = DateFormat('MMMM yyyy');
  static final _monthKey   = DateFormat('yyyy-MM');

  static String currency(double amount)     => _currency.format(amount);
  static String currencyFull(double amount) => _currencyFull.format(amount);

  static String dateShort(DateTime date)  => _dateShort.format(date);
  static String dateMedium(DateTime date) => _dateMedium.format(date);
  static String monthYear(DateTime date)  => _monthYear.format(date);
  static String monthKey(DateTime date)   => _monthKey.format(date);

  static String relativeDate(DateTime date) {
    final now   = DateTime.now();
    final diff  = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7)  return '${diff.inDays} days ago';
    return dateShort(date);
  }

  static String daysUntil(DateTime date) {
    final now  = DateTime.now();
    final diff = date.difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff < 0)  return 'Expired';
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return 'In $diff days';
  }

  static String fileSize(int bytes) {
    if (bytes < 1024)        return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes/1024).toStringAsFixed(1)}KB';
    return '${(bytes/(1024*1024)).toStringAsFixed(1)}MB';
  }
}
