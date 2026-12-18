import 'package:intl/intl.dart';

/// Helper pemformatan mata uang Rupiah dan tanggal/jam.
class AppFormatters {
  const AppFormatters._();

  static final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static final _dateTime = DateFormat('dd MMM yyyy, HH:mm');

  static String rupiah(int amount) => _currency.format(amount);

  static String dateTime(DateTime dt) => _dateTime.format(dt);
}
