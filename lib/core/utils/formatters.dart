import 'package:intl/intl.dart';

class AppFormatters {
  static final _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String money(num amount) => _currency.format(amount);

  static String date(DateTime d) => DateFormat('dd MMM yyyy').format(d);

  static String shortDate(DateTime d) => DateFormat('dd MMM').format(d);

  static String monthYear(DateTime d) => DateFormat('MMM yyyy').format(d);
}
