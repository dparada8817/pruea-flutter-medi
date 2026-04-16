import 'package:intl/intl.dart';

String formatCurrency(double amount) {
  final formatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

String formatDate(DateTime date) {
  return DateFormat('dd/MM/yyyy', 'es').format(date);
}

String formatTime(DateTime time) {
  return DateFormat('HH:mm').format(time);
}

String formatDateTime(DateTime dateTime) {
  return '${formatDate(dateTime)} ${formatTime(dateTime)}';
}

String formatDateLong(DateTime date) {
  return DateFormat('EEEE d MMMM yyyy', 'es').format(date);
}

String formatDayShort(DateTime date) {
  return DateFormat('EEE\nd', 'es').format(date);
}
