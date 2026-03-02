import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _formatter = NumberFormat('#,###', 'en_US');

  static String formatMMK(num amount) {
    return '${_formatter.format(amount)} MMK';
  }

  static String formatShort(num amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M MMK';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K MMK';
    }
    return formatMMK(amount);
  }
}
