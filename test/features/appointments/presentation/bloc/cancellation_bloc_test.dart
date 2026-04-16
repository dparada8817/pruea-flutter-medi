import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/cancellation/cancellation_bloc.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/cancellation/cancellation_event.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/cancellation/cancellation_state.dart';

import '../../../../helpers/mock_repositories.dart';
import '../../../../helpers/test_helpers.dart';

void main() {
  late MockCancelAppointment mockCancelAppointment;
  late MockAppointmentRepository mockAppointmentRepository;
  late CancellationBloc bloc;

  setUp(() {
    mockCancelAppointment = MockCancelAppointment();
    mockAppointmentRepository = MockAppointmentRepository();
    bloc = CancellationBloc(
      cancelAppointment: mockCancelAppointment,
      appointmentRepository: mockAppointmentRepository,
    );
  });

  tearDown(() => bloc.close());

  group('CancellationRequested', () {
    final appointment = createAppointment(
      id: 'A02',
      status: AppointmentStatus.agendada,
      timeSlot: createTimeSlot(
        startTime: DateTime.now().add(const Duration(days: 2)),
      ),
    );

    blocTest<CancellationBloc, CancellationState>(
      'emits [Loading, Preview] when appointment is found',
      build: () {
        when(() => mockAppointmentRepository.getAppointmentById('A02'))
            .thenAnswer((_) async => Right(appointment));
        return bloc;
      },
      act: (bloc) =>
          bloc.add(const CancellationRequested(appointmentId: 'A02')),
      expect: () => [
        const CancellationLoading(),
        isA<CancellationPreview>()
            .having((s) => s.canCancel, 'canCancel', true)
            .having((s) => s.penaltyPercentage, 'penaltyPercentage', 0),
      ],
    );

    blocTest<CancellationBloc, CancellationState>(
      'emits [Loading, Error] when appointment is not found',
      build: () {
        when(() => mockAppointmentRepository.getAppointmentById('X99'))
            .thenAnswer(
          (_) async => const Left(NotFoundFailure('No encontrada')),
        );
        return bloc;
      },
      act: (bloc) =>
          bloc.add(const CancellationRequested(appointmentId: 'X99')),
      expect: () => [
        const CancellationLoading(),
        const CancellationError(message: 'No encontrada'),
      ],
    );
  });

  group('CancellationConfirmed', () {
    final appointment = createAppointment(
      id: 'A02',
      status: AppointmentStatus.cancelada,
    );

    blocTest<CancellationBloc, CancellationState>(
      'emits [Processing, Success] when cancellation succeeds',
      build: () {
        when(() => mockAppointmentRepository.getAppointmentById('A02'))
            .thenAnswer((_) async => Right(createAppointment(
                  id: 'A02',
                  status: AppointmentStatus.agendada,
                  timeSlot: createTimeSlot(
                    startTime: DateTime.now().add(const Duration(days: 2)),
                  ),
                )));
        when(() => mockCancelAppointment(
              appointmentId: any(named: 'appointmentId'),
              currentTime: any(named: 'currentTime'),
            )).thenAnswer((_) async => Right(appointment));
        return bloc;
      },
      act: (bloc) {
        bloc.add(const CancellationRequested(appointmentId: 'A02'));
        bloc.add(const CancellationConfirmed());
      },
      skip: 2, // Skip Loading + Preview
      expect: () => [
        const CancellationProcessing(),
        const CancellationSuccess(penaltyCharged: 0),
      ],
    );

    blocTest<CancellationBloc, CancellationState>(
      'emits [Processing, Error] when cancellation is blocked',
      build: () {
        when(() => mockAppointmentRepository.getAppointmentById('A02'))
            .thenAnswer((_) async => Right(createAppointment(
                  id: 'A02',
                  status: AppointmentStatus.agendada,
                  timeSlot: createTimeSlot(
                    startTime: DateTime.now().add(const Duration(days: 2)),
                  ),
                )));
        when(() => mockCancelAppointment(
              appointmentId: any(named: 'appointmentId'),
              currentTime: any(named: 'currentTime'),
            )).thenAnswer(
          (_) async => const Left(
            CancellationBlockedFailure('Cancelación bloqueada'),
          ),
        );
        return bloc;
      },
      act: (bloc) {
        bloc.add(const CancellationRequested(appointmentId: 'A02'));
        bloc.add(const CancellationConfirmed());
      },
      skip: 2,
      expect: () => [
        const CancellationProcessing(),
        const CancellationError(message: 'Cancelación bloqueada'),
      ],
    );
  });
}
