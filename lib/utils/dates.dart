import 'package:intl/intl.dart';

final DateFormat _dbFormat = DateFormat('yyyy-MM-dd');
final DateFormat _displayFormat = DateFormat('EEE, MMM d, yyyy');

/// Date as stored in order_plans.plan_date: "2026-12-02".
/// This format sorts correctly as plain text, so ORDER BY works on it.
String toDbDate(DateTime date) => _dbFormat.format(date);

/// Date as shown to the user: "Wed, Dec 2, 2026".
String toDisplayDate(DateTime date) => _displayFormat.format(date);
