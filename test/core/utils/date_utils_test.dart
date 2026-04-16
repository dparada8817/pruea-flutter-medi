import 'package:flutter_test/flutter_test.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/utils/date_utils.dart';

void main() {
  group('isBusinessDay', () {
    test('Monday through Friday are business days', () {
      // 2026-04-20 is Monday
      for (var i = 0; i < 5; i++) {
        final date = DateTime(2026, 4, 20 + i);
        expect(isBusinessDay(date), true, reason: 'Day ${date.weekday}');
      }
    });

    test('Saturday is a business day', () {
      final saturday = DateTime(2026, 4, 25); // Saturday
      expect(isBusinessDay(saturday), true);
    });

    test('Sunday is not a business day', () {
      final sunday = DateTime(2026, 4, 26); // Sunday
      expect(isBusinessDay(sunday), false);
    });
  });

  group('getBusinessHours', () {
    test('weekday hours are 6:00 to 20:00', () {
      final monday = DateTime(2026, 4, 20);
      final hours = getBusinessHours(monday);
      expect(hours.startHour, 6);
      expect(hours.endHour, 20);
    });

    test('Saturday hours are 7:00 to 13:00', () {
      final saturday = DateTime(2026, 4, 25);
      final hours = getBusinessHours(saturday);
      expect(hours.startHour, 7);
      expect(hours.endHour, 13);
    });
  });

  group('generateTimeSlots', () {
    test('should return empty list for Sunday', () {
      final sunday = DateTime(2026, 4, 26);
      final slots = generateTimeSlots(
        date: sunday,
        specialty: Specialty.medicinaGeneral,
      );
      expect(slots, isEmpty);
    });

    test('should generate correct slots for weekday Medicina General (30 min)', () {
      final monday = DateTime(2026, 4, 20);
      final slots = generateTimeSlots(
        date: monday,
        specialty: Specialty.medicinaGeneral,
      );
      // 6:00 to 20:00 with 30-min slots = 28 slots
      expect(slots.length, 28);
      expect(slots.first, DateTime(2026, 4, 20, 6, 0));
      expect(slots.last, DateTime(2026, 4, 20, 19, 30));
    });

    test('should generate correct slots for weekday Neurologia (60 min)', () {
      final monday = DateTime(2026, 4, 20);
      final slots = generateTimeSlots(
        date: monday,
        specialty: Specialty.neurologia,
      );
      // 6:00 to 20:00 with 60-min slots = 14 slots
      expect(slots.length, 14);
      expect(slots.first, DateTime(2026, 4, 20, 6, 0));
      expect(slots.last, DateTime(2026, 4, 20, 19, 0));
    });

    test('should generate correct slots for Saturday Cardiologia (45 min)', () {
      final saturday = DateTime(2026, 4, 25);
      final slots = generateTimeSlots(
        date: saturday,
        specialty: Specialty.cardiologia,
      );
      // 7:00 to 13:00 with 45-min slots: 7:00, 7:45, 8:30, 9:15, 10:00, 10:45, 11:30, 12:15
      expect(slots.length, 8);
      expect(slots.first, DateTime(2026, 4, 25, 7, 0));
      expect(slots.last, DateTime(2026, 4, 25, 12, 15));
    });

    test('should not generate slots that exceed business hours', () {
      final monday = DateTime(2026, 4, 20);
      final slots = generateTimeSlots(
        date: monday,
        specialty: Specialty.cardiologia,
      );
      // Each slot is 45 min; last slot must end by 20:00
      for (final slot in slots) {
        final end = slot.add(const Duration(minutes: 45));
        expect(
          end.compareTo(DateTime(2026, 4, 20, 20, 0)) <= 0,
          true,
          reason: 'Slot at $slot ends at $end which exceeds 20:00',
        );
      }
    });
  });

  group('getNextBusinessDays', () {
    test('should return correct number of business days', () {
      final from = DateTime(2026, 4, 17); // Friday
      final days = getNextBusinessDays(5, from: from);
      expect(days.length, 5);
    });

    test('should skip Sundays', () {
      final from = DateTime(2026, 4, 17); // Friday
      final days = getNextBusinessDays(5, from: from);
      for (final day in days) {
        expect(day.weekday, isNot(DateTime.sunday));
      }
    });

    test('should include Saturdays', () {
      final from = DateTime(2026, 4, 17); // Friday
      final days = getNextBusinessDays(3, from: from);
      // Next days: Sat 18, Mon 20, Tue 21
      expect(days[0].weekday, DateTime.saturday);
      expect(days[1].weekday, DateTime.monday);
    });
  });
}
