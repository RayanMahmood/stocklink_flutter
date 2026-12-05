import 'package:intl/intl.dart';

class Formatters {
  static final _money = NumberFormat.currency(
    locale: 'en_PK',
    symbol: 'Rs ',
    decimalDigits: 0,
  );

  static String money(num value) => _money.format(value);
  static String date(DateTime value) => DateFormat('dd MMM yyyy').format(value);
}
