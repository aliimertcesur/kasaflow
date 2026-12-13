import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final NumberFormat _currency = NumberFormat.currency(
    symbol: '₺',
    decimalDigits: 2,
  );

  static final DateFormat _shortDate = DateFormat('dd MMM yyyy');

  static String currencyFromCents(int amountInCents) {
    return _currency.format(amountInCents / 100);
  }

  static String shortDate(DateTime date) {
    return _shortDate.format(date);
  }
}
