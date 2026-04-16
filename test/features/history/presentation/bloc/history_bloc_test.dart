import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_bloc.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_event.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_state.dart';

import '../../../../helpers/mock_repositories.dart';
import '../../../../helpers/test_helpers.dart';

void main() {
  late MockGetPatientAppointments mockGetPatientAppointments;
  late MockConfirmAppointment mockConfirmAppointment;
  late HistoryBloc bloc;

  setUp(() {
    mockGetPatientAppointments = MockGetPatientAppointments();
    mockConfirmAppointment = MockConfirmAppointment();
    bloc = HistoryBloc(
      getPatientAppointments: mockGetPatientAppointments,
      confirmAppointment: mockConfirmAppointment,
    );

    registerFallbackValue(
      const AppointmentFilter(),
    );
  });

  tearDown(() => bloc.close());

  group('HistoryLoadRequested', () {
    final appointments = [
      createAppointment(id: 'A01', status: AppointmentStatus.completada),
      createAppointment(id: 'A02', status: AppointmentStatus.agendada),
    ];

    blocTest<HistoryBloc, HistoryState>(
      'emits [Loading, Loaded] when appointments exist',
      build: () {
        when(() => mockGetPatientAppointments(
              patientId: any(named: 'patientId'),
              filter: any(named: 'filter'),
            )).thenAnswer((_) async => Right(appointments));
        return bloc;
      },
      act: (bloc) => bloc.add(const HistoryLoadRequested()),
      expect: () => [
        const HistoryLoading(),
        HistoryLoaded(appointments: appointments),
      ],
    );

    blocTest<HistoryBloc, HistoryState>(
      'emits [Loading, Empty] when no appointments exist',
      build: () {
        when(() => mockGetPatientAppointments(
              patientId: any(named: 'patientId'),
              filter: any(named: 'filter'),
            )).thenAnswer((_) async => const Right([]));
        return bloc;
      },
      act: (bloc) => bloc.add(const HistoryLoadRequested()),
      expect: () => [
        const HistoryLoading(),
        const HistoryEmpty(),
      ],
    );

    blocTest<HistoryBloc, HistoryState>(
      'emits [Loading, Error] on failure',
      build: () {
        when(() => mockGetPatientAppointments(
              patientId: any(named: 'patientId'),
              filter: any(named: 'filter'),
            )).thenAnswer(
          (_) async => const Left(ValidationFailure('Error')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(const HistoryLoadRequested()),
      expect: () => [
        const HistoryLoading(),
        const HistoryError(message: 'Error'),
      ],
    );
  });

  group('HistoryFilterChanged', () {
    final appointments = [
      createAppointment(id: 'A01', status: AppointmentStatus.agendada),
    ];
    const filter = AppointmentFilter(status: AppointmentStatus.agendada);

    blocTest<HistoryBloc, HistoryState>(
      'emits [Loading, Loaded] with filtered results',
      build: () {
        when(() => mockGetPatientAppointments(
              patientId: any(named: 'patientId'),
              filter: any(named: 'filter'),
            )).thenAnswer((_) async => Right(appointments));
        return bloc;
      },
      act: (bloc) => bloc.add(const HistoryFilterChanged(filter)),
      expect: () => [
        const HistoryLoading(),
        HistoryLoaded(appointments: appointments, activeFilter: filter),
      ],
    );
  });
}
