import 'package:medi_citas/core/enums/specialty.dart';

bool isBusinessDay(DateTime date) {
  return date.weekday >= DateTime.monday && date.weekday <= DateTime.saturday;
}

({int startHour, int endHour}) getBusinessHours(DateTime date) {
  if (date.weekday == DateTime.saturday) {
    return (startHour: 7, endHour: 13);
  }
  return (startHour: 6, endHour: 20);
}

List<DateTime> generateTimeSlots({
  required DateTime date,
  required Specialty specialty,
}) {
  if (!isBusinessDay(date)) return [];

  final hours = getBusinessHours(date);
  final duration = specialty.durationMinutes;
  final slots = <DateTime>[];

  var current = DateTime(date.year, date.month, date.day, hours.startHour);
  final endOfDay = DateTime(date.year, date.month, date.day, hours.endHour);

  while (current.add(Duration(minutes: duration)).compareTo(endOfDay) <= 0) {
    slots.add(current);
    current = current.add(Duration(minutes: duration));
  }

  return slots;
}

List<DateTime> getNextBusinessDays(int count, {DateTime? from}) {
  final start = from ?? DateTime.now();
  final days = <DateTime>[];
  var current = DateTime(start.year, start.month, start.day)
      .add(const Duration(days: 1));

  while (days.length < count) {
    if (isBusinessDay(current)) {
      days.add(current);
    }
    current = current.add(const Duration(days: 1));
  }

  return days;
}
