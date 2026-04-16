import 'package:flutter_test/flutter_test.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/enums/time_slot_type.dart';
import 'package:medi_citas/core/utils/tariff_calculator.dart';

void main() {
  group('calculateTariff', () {
    test('should return correct base tariff for each specialty', () {
      for (final specialty in Specialty.values) {
        final result = calculateTariff(
          specialty: specialty,
          appointmentHour: 10,
          hasFollowUp: false,
        );
        expect(result.baseTariff, specialty.baseTariff);
      }
    });

    test('should apply TEMPRANA multiplier (1.20) for hours 6-8', () {
      final result = calculateTariff(
        specialty: Specialty.medicinaGeneral,
        appointmentHour: 7,
        hasFollowUp: false,
      );
      expect(result.slotType, TimeSlotType.temprana);
      expect(result.multiplier, 1.20);
      expect(result.subtotal, 50000 * 1.20);
      expect(result.finalAmount, 50000 * 1.20);
    });

    test('should apply REGULAR multiplier (1.00) for hours 9-16', () {
      final result = calculateTariff(
        specialty: Specialty.medicinaGeneral,
        appointmentHour: 10,
        hasFollowUp: false,
      );
      expect(result.slotType, TimeSlotType.regular);
      expect(result.multiplier, 1.00);
      expect(result.subtotal, 50000.0);
      expect(result.finalAmount, 50000.0);
    });

    test('should apply PREMIUM multiplier (1.30) for hours 17-20', () {
      final result = calculateTariff(
        specialty: Specialty.medicinaGeneral,
        appointmentHour: 18,
        hasFollowUp: false,
      );
      expect(result.slotType, TimeSlotType.premium);
      expect(result.multiplier, 1.30);
      expect(result.subtotal, 50000 * 1.30);
      expect(result.finalAmount, 50000 * 1.30);
    });

    test('should apply 15% follow-up discount when hasFollowUp is true', () {
      final result = calculateTariff(
        specialty: Specialty.cardiologia,
        appointmentHour: 10,
        hasFollowUp: true,
      );
      final expectedSubtotal = 85000 * 1.00;
      final expectedDiscount = expectedSubtotal * 0.15;
      expect(result.followUpApplied, true);
      expect(result.discount, expectedDiscount);
      expect(result.finalAmount, expectedSubtotal - expectedDiscount);
    });

    test('should NOT apply discount when hasFollowUp is false', () {
      final result = calculateTariff(
        specialty: Specialty.cardiologia,
        appointmentHour: 10,
        hasFollowUp: false,
      );
      expect(result.followUpApplied, false);
      expect(result.discount, 0.0);
      expect(result.finalAmount, result.subtotal);
    });

    test(
      'should match spec example: Cardiologia at 18:00 PREMIUM with follow-up = \$93,925',
      () {
        final result = calculateTariff(
          specialty: Specialty.cardiologia,
          appointmentHour: 18,
          hasFollowUp: true,
        );
        expect(result.baseTariff, 85000);
        expect(result.slotType, TimeSlotType.premium);
        expect(result.multiplier, 1.30);
        expect(result.subtotal, 110500.0);
        expect(result.discount, 16575.0);
        expect(result.finalAmount, 93925.0);
      },
    );

    test('should classify hour 6 as TEMPRANA', () {
      final result = calculateTariff(
        specialty: Specialty.pediatria,
        appointmentHour: 6,
        hasFollowUp: false,
      );
      expect(result.slotType, TimeSlotType.temprana);
    });

    test('should classify hour 8 as TEMPRANA', () {
      final result = calculateTariff(
        specialty: Specialty.pediatria,
        appointmentHour: 8,
        hasFollowUp: false,
      );
      expect(result.slotType, TimeSlotType.temprana);
    });

    test('should classify hour 9 as REGULAR', () {
      final result = calculateTariff(
        specialty: Specialty.pediatria,
        appointmentHour: 9,
        hasFollowUp: false,
      );
      expect(result.slotType, TimeSlotType.regular);
    });

    test('should classify hour 16 as REGULAR', () {
      final result = calculateTariff(
        specialty: Specialty.pediatria,
        appointmentHour: 16,
        hasFollowUp: false,
      );
      expect(result.slotType, TimeSlotType.regular);
    });

    test('should classify hour 17 as PREMIUM', () {
      final result = calculateTariff(
        specialty: Specialty.pediatria,
        appointmentHour: 17,
        hasFollowUp: false,
      );
      expect(result.slotType, TimeSlotType.premium);
    });

    test('should calculate Neurologia TEMPRANA with follow-up correctly', () {
      final result = calculateTariff(
        specialty: Specialty.neurologia,
        appointmentHour: 7,
        hasFollowUp: true,
      );
      final expectedSubtotal = 95000 * 1.20;
      final expectedDiscount = expectedSubtotal * 0.15;
      expect(result.subtotal, expectedSubtotal);
      expect(result.discount, expectedDiscount);
      expect(result.finalAmount, expectedSubtotal - expectedDiscount);
    });

    test('should calculate Oftalmologia REGULAR without follow-up', () {
      final result = calculateTariff(
        specialty: Specialty.oftalmologia,
        appointmentHour: 14,
        hasFollowUp: false,
      );
      expect(result.subtotal, 65000.0);
      expect(result.discount, 0.0);
      expect(result.finalAmount, 65000.0);
    });
  });
}
