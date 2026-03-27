import 'package:intl/intl.dart';

String formatTimeLabel(DateTime value) => DateFormat('HH:mm').format(value);

DateTime floorToMinute(DateTime value) {
  return DateTime(
    value.year,
    value.month,
    value.day,
    value.hour,
    value.minute,
  );
}
