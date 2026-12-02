import 'package:intl/intl.dart';

final NumberFormat _currency = NumberFormat.simpleCurrency(locale: 'en_US');

/// Formats whole cents as dollars: 2100 -> "$21.00".
String formatCents(int cents) => _currency.format(cents / 100);
