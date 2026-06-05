import 'package:intl/intl.dart';

final _currency = NumberFormat.currency(symbol: 'RWF ', decimalDigits: 0);

String formatCurrency(double v) => _currency.format(v);

String formatDate(DateTime d) => DateFormat('MMM d, yyyy').format(d);

String formatDateShort(DateTime d) => DateFormat('MMM d').format(d);

String formatMonth(DateTime d) => DateFormat('MMMM yyyy').format(d);

String monthKey(DateTime d) => DateFormat('yyyy-MM').format(d);

String dayLabel(DateTime d) => DateFormat('EEE').format(d);

String weekdayShort(DateTime d) => DateFormat('E').format(d);
