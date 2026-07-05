import 'package:intl/intl.dart';

class AppFormatters {
  static final _currencyIndian = NumberFormat('##,##,###', 'en_IN');
  static String inr(num value) => '₹${_currencyIndian.format(value)}';
  static String dayMonthYear(DateTime date) => DateFormat('dd MMM yyyy').format(date);
}
