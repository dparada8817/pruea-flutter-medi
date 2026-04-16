import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_bloc.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_event.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_state.dart';

import '../../../../helpers/mock_repositories.dart';
import '../../../../helpers/test_helpers.dart';

void main() {
  late MockGetAvailableSlots mockGetAvailableSlots;
  late MockCalculateAppointmentTariff mockCalculateTariff;
  late MockScheduleAppointment mockScheduleAppointment;
  late SchedulingBloc bloc;

  final doctor = createDoctor();
  final tariff = createTariff();
  final appointment = createAppointment();
  final availableSlots = [
    DateTime(2026, 4, 20, 10, 0),
    DateTime(2026, 4, 20, 11, 0),
    DateTime(2026, 4, 20, 14, 0),
  ];

  setUp(() {
    mockGetAvailableSlots = MockGetAvailableSlots();
    mockCalculateTariff = MockCalculateAppointmentTariff();
    mockScheduleAppointment = MockScheduleAppointment();
    bloc = SchedulingBloc(
      getAvailableSlots: mockGetAvailableSlots,
      calculateTariff: mockCalculateTariff,
      scheduleAppointment: mockScheduleAppointment,
    );

    registerFallbackValue(doctor);
    registerFallbackValue(DateTime(2026, 4, 20));
  });

  tearDown(() => bloc.close());

  group('SchedulingStarted', () {
    blocTest<SchedulingBloc, SchedulingState>(
      'emits [DateSelection] when started without preselected slot',
      build: () => bloc,
      act: (bloc) => bloc.add(SchedulingStarted(doctor: doctor)),
      expect: () => [
        SchedulingDateSelection(doctor: doctor),
      ],
    );
  });

  group('SchedulingDateSelected', () {
    final date = DateTime(2026, 4, 20);

    blocTest<SchedulingBloc, SchedulingState>(
      'emits [SlotsLoading, SlotsLoaded] when slots are available',
      build: () {
        when(() => mockGetAvailableSlots(
              doctor: any(named: 'doctor'),
              date: any(named: 'date'),
              excludeAppointmentId: any(named: 'excludeAppointmentId'),
            )).thenAnswer((_) async => Right(availableSlots));
        return bloc;
      },
      seed: () => SchedulingDateSelection(doctor: doctor),
      act: (bloc) {
        bloc.add(SchedulingStarted(doctor: doctor));
        bloc.add(SchedulingDateSelected(date));
      },
      skip: 1, // Skip SchedulingStarted state
      expect: () => [
        SchedulingSlotsLoading(doctor: doctor, date: date),
        SchedulingSlotsLoaded(
          doctor: doctor,
          date: date,
          availableSlots: availableSlots,
        ),
      ],
    );
  });

  group('SchedulingSlotSelected', () {
    final slotStart = DateTime(2026, 4, 20, 10, 0);

    blocTest<SchedulingBloc, SchedulingState>(
      'emits [Confirmation] with tariff when slot is selected',
      build: () {
        when(() => mockCalculateTariff(
              specialty: any(named: 'specialty'),
              appointmentHour: any(named: 'appointmentHour'),
              patientId: any(named: 'patientId'),
              doctorId: any(named: 'doctorId'),
            )).thenAnswer((_) async => Right(tariff));
        return bloc;
      },
      act: (bloc) {
        bloc.add(SchedulingStarted(doctor: doctor));
        bloc.add(SchedulingSlotSelected(slotStart));
      },
      skip: 1, // Skip SchedulingStarted state
      expect: () => [
        SchedulingConfirmation(
          doctor: doctor,
          slotStart: slotStart,
          tariff: tariff,
        ),
      ],
    );
  });

  group('SchedulingConfirmed', () {
    final slotStart = DateTime(2026, 4, 20, 10, 0);

    blocTest<SchedulingBloc, SchedulingState>(
      'emits [Processing, Success] when appointment is scheduled',
      build: () {
        when(() => mockCalculateTariff(
              specialty: any(named: 'specialty'),
              appointmentHour: any(named: 'appointmentHour'),
              patientId: any(named: 'patientId'),
              doctorId: any(named: 'doctorId'),
            )).thenAnswer((_) async => Right(tariff));
        when(() => mockScheduleAppointment(
              patientId: any(named: 'patientId'),
              doctor: any(named: 'doctor'),
              slotStart: any(named: 'slotStart'),
            )).thenAnswer((_) async => Right(appointment));
        return bloc;
      },
      act: (bloc) {
        bloc.add(SchedulingStarted(doctor: doctor));
        bloc.add(SchedulingSlotSelected(slotStart));
        bloc.add(const SchedulingConfirmed());
      },
      skip: 2, // Skip Started and SlotSelected states
      expect: () => [
        const SchedulingProcessing(),
        SchedulingSuccess(appointment: appointment),
      ],
    );

    blocTest<SchedulingBloc, SchedulingState>(
      'emits [Processing, Error] when scheduling fails with conflict',
      build: () {
        when(() => mockCalculateTariff(
              specialty: any(named: 'specialty'),
              appointmentHour: any(named: 'appointmentHour'),
              patientId: any(named: 'patientId'),
              doctorId: any(named: 'doctorId'),
            )).thenAnswer((_) async => Right(tariff));
        when(() => mockScheduleAppointment(
              patientId: any(named: 'patientId'),
              doctor: any(named: 'doctor'),
              slotStart: any(named: 'slotStart'),
            )).thenAnswer(
          (_) async => const Left(ConflictFailure('Conflicto de horario')),
        );
        return bloc;
      },
      act: (bloc) {
        bloc.add(SchedulingStarted(doctor: doctor));
        bloc.add(SchedulingSlotSelected(slotStart));
        bloc.add(const SchedulingConfirmed());
      },
      skip: 2,
      expect: () => [
        const SchedulingProcessing(),
        SchedulingError(message: 'Conflicto de horario', doctor: doctor),
      ],
    );
  });
}
