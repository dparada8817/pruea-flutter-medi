import 'package:flutter_test/flutter_test.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/utils/state_machine.dart';

void main() {
  group('isValidTransition', () {
    group('from AGENDADA', () {
      test('can transition to CONFIRMADA', () {
        expect(
          isValidTransition(AppointmentStatus.agendada, AppointmentStatus.confirmada),
          true,
        );
      });

      test('can transition to CANCELADA', () {
        expect(
          isValidTransition(AppointmentStatus.agendada, AppointmentStatus.cancelada),
          true,
        );
      });

      test('cannot transition to EN_CURSO', () {
        expect(
          isValidTransition(AppointmentStatus.agendada, AppointmentStatus.enCurso),
          false,
        );
      });

      test('cannot transition to COMPLETADA', () {
        expect(
          isValidTransition(AppointmentStatus.agendada, AppointmentStatus.completada),
          false,
        );
      });
    });

    group('from CONFIRMADA', () {
      test('can transition to EN_CURSO', () {
        expect(
          isValidTransition(AppointmentStatus.confirmada, AppointmentStatus.enCurso),
          true,
        );
      });

      test('can transition to CANCELADA', () {
        expect(
          isValidTransition(AppointmentStatus.confirmada, AppointmentStatus.cancelada),
          true,
        );
      });

      test('can transition to NO_ASISTIO', () {
        expect(
          isValidTransition(AppointmentStatus.confirmada, AppointmentStatus.noAsistio),
          true,
        );
      });

      test('cannot transition to AGENDADA', () {
        expect(
          isValidTransition(AppointmentStatus.confirmada, AppointmentStatus.agendada),
          false,
        );
      });
    });

    group('from EN_CURSO', () {
      test('can transition to COMPLETADA', () {
        expect(
          isValidTransition(AppointmentStatus.enCurso, AppointmentStatus.completada),
          true,
        );
      });

      test('cannot transition to CANCELADA', () {
        expect(
          isValidTransition(AppointmentStatus.enCurso, AppointmentStatus.cancelada),
          false,
        );
      });
    });

    group('terminal states', () {
      test('COMPLETADA cannot transition to any state', () {
        for (final target in AppointmentStatus.values) {
          expect(
            isValidTransition(AppointmentStatus.completada, target),
            false,
          );
        }
      });

      test('CANCELADA cannot transition to any state', () {
        for (final target in AppointmentStatus.values) {
          expect(
            isValidTransition(AppointmentStatus.cancelada, target),
            false,
          );
        }
      });

      test('NO_ASISTIO cannot transition to any state', () {
        for (final target in AppointmentStatus.values) {
          expect(
            isValidTransition(AppointmentStatus.noAsistio, target),
            false,
          );
        }
      });
    });
  });

  group('getValidTransitions', () {
    test('AGENDADA can go to CONFIRMADA and CANCELADA', () {
      final transitions = getValidTransitions(AppointmentStatus.agendada);
      expect(transitions, containsAll([AppointmentStatus.confirmada, AppointmentStatus.cancelada]));
      expect(transitions.length, 2);
    });

    test('CONFIRMADA can go to EN_CURSO, CANCELADA, NO_ASISTIO', () {
      final transitions = getValidTransitions(AppointmentStatus.confirmada);
      expect(
        transitions,
        containsAll([
          AppointmentStatus.enCurso,
          AppointmentStatus.cancelada,
          AppointmentStatus.noAsistio,
        ]),
      );
      expect(transitions.length, 3);
    });

    test('EN_CURSO can go to COMPLETADA only', () {
      final transitions = getValidTransitions(AppointmentStatus.enCurso);
      expect(transitions, [AppointmentStatus.completada]);
    });

    test('terminal states have no valid transitions', () {
      expect(getValidTransitions(AppointmentStatus.completada), isEmpty);
      expect(getValidTransitions(AppointmentStatus.cancelada), isEmpty);
      expect(getValidTransitions(AppointmentStatus.noAsistio), isEmpty);
    });
  });
}
