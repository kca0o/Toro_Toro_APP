import 'package:intl/intl.dart';

final NumberFormat _currency = NumberFormat.simpleCurrency(locale: 'en_US');

String formatCents(int cents) => _currency.format(cents / 100);

String itemCountLabel(int count) => '$count ${count == 1 ? 'item' : 'items'}';

final RegExp _dollarsPattern = RegExp(r'^(\d{0,6})(?:\.(\d{1,2}))?$');

// Reads the digits directly to avoid floating-point rounding (0.29 * 100).
int? parseDollarsToCents(String input) {
  final match = _dollarsPattern.firstMatch(input.trim());
  if (match == null) return null;

  final whole = match.group(1)!;
  final fraction = match.group(2) ?? '';
  if (whole.isEmpty && fraction.isEmpty) return null;

  final dollars = whole.isEmpty ? 0 : int.parse(whole);
  final cents = fraction.isEmpty ? 0 : int.parse(fraction.padRight(2, '0'));
  return dollars * 100 + cents;
}
