import 'package:intl/intl.dart';

final NumberFormat _currency = NumberFormat.simpleCurrency(locale: 'en_US');

// Formats whole cents as dollars: 2100 -> "$21.00".
String formatCents(int cents) => _currency.format(cents / 100);

// Up to 6 dollar digits, then an optional point with 1 or 2 cent digits.
final RegExp _dollarsPattern = RegExp(r'^(\d{0,6})(?:\.(\d{1,2}))?$');

// Parses a dollar amount into whole cents: "21.5" -> 2150, "8" -> 800.
// Returns null for anything else
// Parsing the digits directly avoids floating-point errors like 0.29 * 100.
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
