import 'package:intl/intl.dart';

final DateFormat _dbFormat = DateFormat('yyyy-MM-dd');
final DateFormat _displayFormat = DateFormat('EEE, MMM d, yyyy');

// Stored format; it sorts correctly as text, so ORDER BY plan_date works.
String toDbDate(DateTime date) => _dbFormat.format(date);

String toDisplayDate(DateTime date) => _displayFormat.format(date);
