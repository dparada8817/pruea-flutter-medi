import 'package:flutter_test/flutter_test.dart';
import 'package:medi_citas/core/utils/conflict_validator.dart';

void main() {
  group('hasPatientConflict', () {
    test('should detect overlapping patient appointments', () {
      final result = hasPatientConflict(
        proposedStart: DateTime(2026, 4, 20, 10, 0),
        proposedEnd: DateTime(2026, 4, 20, 10, 30),
        patientAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 10, 15),
            end: DateTime(2026, 4, 20, 10, 45),
          ),
        ],
      );
      expect(result, true);
    });

    test('should allow non-overlapping patient appointments', () {
      final result = hasPatientConflict(
        proposedStart: DateTime(2026, 4, 20, 11, 0),
        proposedEnd: DateTime(2026, 4, 20, 11, 30),
        patientAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 10, 0),
            end: DateTime(2026, 4, 20, 10, 30),
          ),
        ],
      );
      expect(result, false);
    });

    test('should allow adjacent patient appointments (no gap needed)', () {
      final result = hasPatientConflict(
        proposedStart: DateTime(2026, 4, 20, 10, 30),
        proposedEnd: DateTime(2026, 4, 20, 11, 0),
        patientAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 10, 0),
            end: DateTime(2026, 4, 20, 10, 30),
          ),
        ],
      );
      expect(result, false);
    });

    test('should return false when patient has no existing appointments', () {
      final result = hasPatientConflict(
        proposedStart: DateTime(2026, 4, 20, 10, 0),
        proposedEnd: DateTime(2026, 4, 20, 10, 30),
        patientAppointments: [],
      );
      expect(result, false);
    });
  });

  group('hasDoctorConflict', () {
    test('should detect overlapping doctor appointments', () {
      final result = hasDoctorConflict(
        proposedStart: DateTime(2026, 4, 20, 10, 0),
        proposedEnd: DateTime(2026, 4, 20, 10, 30),
        doctorAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 10, 15),
            end: DateTime(2026, 4, 20, 10, 45),
          ),
        ],
      );
      expect(result, true);
    });

    test('should enforce 10-minute buffer between doctor appointments', () {
      // Doctor has appointment 9:00-9:30
      // Proposed: 9:30-10:00 — should conflict because of 10-min buffer
      final result = hasDoctorConflict(
        proposedStart: DateTime(2026, 4, 20, 9, 30),
        proposedEnd: DateTime(2026, 4, 20, 10, 0),
        doctorAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 9, 0),
            end: DateTime(2026, 4, 20, 9, 30),
          ),
        ],
      );
      expect(result, true);
    });

    test(
      'spec example: 30-min at 9:00, next available at 9:40',
      () {
        // Doctor has 30-min appointment at 9:00 (ends 9:30)
        // Next slot at 9:40 should be free (9:30 + 10min buffer = 9:40)
        final result = hasDoctorConflict(
          proposedStart: DateTime(2026, 4, 20, 9, 40),
          proposedEnd: DateTime(2026, 4, 20, 10, 10),
          doctorAppointments: [
            SlotInfo(
              start: DateTime(2026, 4, 20, 9, 0),
              end: DateTime(2026, 4, 20, 9, 30),
            ),
          ],
        );
        expect(result, false);
      },
    );

    test('should detect conflict within buffer zone', () {
      // Doctor has appointment 9:00-9:30, buffer until 9:40
      // Proposed at 9:35 should conflict
      final result = hasDoctorConflict(
        proposedStart: DateTime(2026, 4, 20, 9, 35),
        proposedEnd: DateTime(2026, 4, 20, 10, 5),
        doctorAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 9, 0),
            end: DateTime(2026, 4, 20, 9, 30),
          ),
        ],
      );
      expect(result, true);
    });

    test('should handle multiple doctor appointments', () {
      final result = hasDoctorConflict(
        proposedStart: DateTime(2026, 4, 20, 11, 0),
        proposedEnd: DateTime(2026, 4, 20, 11, 45),
        doctorAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 9, 0),
            end: DateTime(2026, 4, 20, 9, 30),
          ),
          SlotInfo(
            start: DateTime(2026, 4, 20, 10, 0),
            end: DateTime(2026, 4, 20, 10, 45),
          ),
          SlotInfo(
            start: DateTime(2026, 4, 20, 11, 30),
            end: DateTime(2026, 4, 20, 12, 15),
          ),
        ],
      );
      expect(result, true);
    });
  });

  group('hasScheduleConflict', () {
    test('should return true if patient has conflict', () {
      final result = hasScheduleConflict(
        proposedStart: DateTime(2026, 4, 20, 10, 0),
        proposedEnd: DateTime(2026, 4, 20, 10, 30),
        patientAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 10, 15),
            end: DateTime(2026, 4, 20, 10, 45),
          ),
        ],
        doctorAppointments: [],
      );
      expect(result, true);
    });

    test('should return true if doctor has conflict', () {
      final result = hasScheduleConflict(
        proposedStart: DateTime(2026, 4, 20, 10, 0),
        proposedEnd: DateTime(2026, 4, 20, 10, 30),
        patientAppointments: [],
        doctorAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 10, 15),
            end: DateTime(2026, 4, 20, 10, 45),
          ),
        ],
      );
      expect(result, true);
    });

    test('should return false if no conflicts exist', () {
      final result = hasScheduleConflict(
        proposedStart: DateTime(2026, 4, 20, 14, 0),
        proposedEnd: DateTime(2026, 4, 20, 14, 30),
        patientAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 10, 0),
            end: DateTime(2026, 4, 20, 10, 30),
          ),
        ],
        doctorAppointments: [
          SlotInfo(
            start: DateTime(2026, 4, 20, 11, 0),
            end: DateTime(2026, 4, 20, 11, 45),
          ),
        ],
      );
      expect(result, false);
    });
  });
}
