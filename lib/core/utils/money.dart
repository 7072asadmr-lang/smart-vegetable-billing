import 'package:intl/intl.dart';

class Money {
  Money._();

  static final _format = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs ', decimalDigits: 0);

  static String format(num value) => _format.format(value.round());

  static double clean(num value) {
    if (value.isNaN || value.isInfinite || value < 0) return 0;
    return double.parse(value.toStringAsFixed(2));
  }
}
