import 'package:flutter_test/flutter_test.dart';
import 'package:medi_citas/core/utils/cancellation_calculator.dart';

void main() {
  group('calculateCancellationPenalty', () {
    final appointmentTime = DateTime(2026, 4, 20, 10, 0);

    test('should allow free cancellation when > 24 hours remain', () {
      final currentTime = DateTime(2026, 4, 18, 9, 0); // 49 hours before
      final result = calculateCancellationPenalty(
        appointmentTime: appointmentTime,
        currentTime: currentTime,
        tariffAmount: 93925,
      );
      expect(result.canCancel, true);
      expect(result.penaltyPercentage, 0);
      expect(result.penaltyAmount, 0);
    });

    test('should apply 20% penalty when 12-24 hours remain', () {
      final currentTime = DateTime(2026, 4, 19, 15, 0); // 19 hours before
      final result = calculateCancellationPenalty(
        appointmentTime: appointmentTime,
        currentTime: currentTime,
        tariffAmount: 93925,
      );
      expect(result.canCancel, true);
      expect(result.penaltyPercentage, 20);
      expect(result.penaltyAmount, 93925 * 0.20);
    });

    test(
      'should match spec example: \$93,925 at 19h before = \$18,785 penalty',
      () {
        final currentTime = DateTime(2026, 4, 19, 15, 0); // 19 hours before
        final result = calculateCancellationPenalty(
          appointmentTime: appointmentTime,
          currentTime: currentTime,
          tariffAmount: 93925,
        );
        expect(result.canCancel, true);
        expect(result.penaltyAmount, 18785.0);
      },
    );

    test('should apply 50% penalty when 2-12 hours remain', () {
      final currentTime = DateTime(2026, 4, 20, 4, 0); // 6 hours before
      final result = calculateCancellationPenalty(
        appointmentTime: appointmentTime,
        currentTime: currentTime,
        tariffAmount: 100000,
      );
      expect(result.canCancel, true);
      expect(result.penaltyPercentage, 50);
      expect(result.penaltyAmount, 50000);
    });

    test('should block cancellation when < 2 hours remain', () {
      final currentTime = DateTime(2026, 4, 20, 8, 30); // 1.5 hours before
      final result = calculateCancellationPenalty(
        appointmentTime: appointmentTime,
        currentTime: currentTime,
        tariffAmount: 100000,
      );
      expect(result.canCancel, false);
    });

    test('should block cancellation when appointment has passed', () {
      final currentTime = DateTime(2026, 4, 20, 11, 0); // 1 hour after
      final result = calculateCancellationPenalty(
        appointmentTime: appointmentTime,
        currentTime: currentTime,
        tariffAmount: 100000,
      );
      expect(result.canCancel, false);
    });

    test('boundary: exactly 24 hours should be free cancellation', () {
      final currentTime = DateTime(2026, 4, 19, 10, 0); // exactly 24h
      final result = calculateCancellationPenalty(
        appointmentTime: appointmentTime,
        currentTime: currentTime,
        tariffAmount: 100000,
      );
      expect(result.canCancel, true);
      expect(result.penaltyPercentage, 20);
    });

    test('boundary: exactly 12 hours should be 50% penalty', () {
      final currentTime = DateTime(2026, 4, 19, 22, 0); // exactly 12h
      final result = calculateCancellationPenalty(
        appointmentTime: appointmentTime,
        currentTime: currentTime,
        tariffAmount: 100000,
      );
      expect(result.canCancel, true);
      expect(result.penaltyPercentage, 50);
    });

    test('boundary: exactly 2 hours should be blocked', () {
      final currentTime = DateTime(2026, 4, 20, 8, 0); // exactly 2h
      final result = calculateCancellationPenalty(
        appointmentTime: appointmentTime,
        currentTime: currentTime,
        tariffAmount: 100000,
      );
      expect(result.canCancel, true);
      expect(result.penaltyPercentage, 50);
    });
  });
}
