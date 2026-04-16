import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/doctors/presentation/bloc/doctor_list_bloc.dart';
import 'package:medi_citas/features/doctors/presentation/bloc/doctor_list_event.dart';
import 'package:medi_citas/features/doctors/presentation/bloc/doctor_list_state.dart';

import '../../../../helpers/mock_repositories.dart';
import '../../../../helpers/test_helpers.dart';

void main() {
  late MockGetDoctorsBySpecialty mockGetDoctorsBySpecialty;
  late MockSearchDoctors mockSearchDoctors;
  late DoctorListBloc bloc;

  setUp(() {
    mockGetDoctorsBySpecialty = MockGetDoctorsBySpecialty();
    mockSearchDoctors = MockSearchDoctors();
    bloc = DoctorListBloc(
      getDoctorsBySpecialty: mockGetDoctorsBySpecialty,
      searchDoctors: mockSearchDoctors,
    );
  });

  tearDown(() => bloc.close());

  group('SpecialtySelected', () {
    final doctorAvailabilities = [
      createDoctorAvailability(),
    ];

    blocTest<DoctorListBloc, DoctorListState>(
      'emits [Loading, Loaded] when doctors are found',
      build: () {
        when(() => mockGetDoctorsBySpecialty(any()))
            .thenAnswer((_) async => Right(doctorAvailabilities));
        return bloc;
      },
      act: (bloc) =>
          bloc.add(const SpecialtySelected(Specialty.cardiologia)),
      expect: () => [
        const DoctorListLoading(),
        DoctorListLoaded(
          doctors: doctorAvailabilities,
          specialty: Specialty.cardiologia,
        ),
      ],
    );

    blocTest<DoctorListBloc, DoctorListState>(
      'emits [Loading, Empty] when no doctors are found',
      build: () {
        when(() => mockGetDoctorsBySpecialty(any()))
            .thenAnswer((_) async => const Right([]));
        return bloc;
      },
      act: (bloc) =>
          bloc.add(const SpecialtySelected(Specialty.cardiologia)),
      expect: () => [
        const DoctorListLoading(),
        const DoctorListEmpty(specialty: Specialty.cardiologia),
      ],
    );

    blocTest<DoctorListBloc, DoctorListState>(
      'emits [Loading, Error] on failure',
      build: () {
        when(() => mockGetDoctorsBySpecialty(any())).thenAnswer(
          (_) async => const Left(ValidationFailure('Error')),
        );
        return bloc;
      },
      act: (bloc) =>
          bloc.add(const SpecialtySelected(Specialty.cardiologia)),
      expect: () => [
        const DoctorListLoading(),
        const DoctorListError(message: 'Error'),
      ],
    );
  });

  group('DoctorSearchQueryChanged', () {
    final doctorAvailabilities = [
      createDoctorAvailability(),
    ];

    blocTest<DoctorListBloc, DoctorListState>(
      'emits [Loading, Loaded] when search finds doctors',
      build: () {
        when(() => mockGetDoctorsBySpecialty(any()))
            .thenAnswer((_) async => Right(doctorAvailabilities));
        when(() => mockSearchDoctors(any(), specialty: any(named: 'specialty')))
            .thenAnswer((_) async => Right(doctorAvailabilities));
        return bloc;
      },
      act: (bloc) {
        bloc.add(const SpecialtySelected(Specialty.cardiologia));
        bloc.add(const DoctorSearchQueryChanged('Ana'));
      },
      skip: 2, // Skip the SpecialtySelected states
      expect: () => [
        const DoctorListLoading(),
        DoctorListLoaded(
          doctors: doctorAvailabilities,
          specialty: Specialty.cardiologia,
          searchQuery: 'Ana',
        ),
      ],
    );
  });
}
