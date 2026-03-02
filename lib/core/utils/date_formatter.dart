import 'package:intl/intl.dart';

class DateFormatter {
  static final _display = DateFormat('dd MMM yyyy');
  static final _api = DateFormat('yyyy-MM-dd');
  static final _dayMonth = DateFormat('dd MMM');

  static String toDisplay(DateTime date) => _display.format(date);
  static String toApi(DateTime date) => _api.format(date);
  static String toDayMonth(DateTime date) => _dayMonth.format(date);

  static DateTime fromApi(String s) => _api.parse(s);

  static int nightsBetween(DateTime from, DateTime to) =>
      to.difference(from).inDays;
}
