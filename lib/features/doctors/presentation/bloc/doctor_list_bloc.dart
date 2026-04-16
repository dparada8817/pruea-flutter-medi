import 'package:bloc/bloc.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/features/doctors/domain/usecases/get_doctors_by_specialty.dart';
import 'package:medi_citas/features/doctors/domain/usecases/search_doctors.dart';
import 'package:medi_citas/features/doctors/presentation/bloc/doctor_list_event.dart';
import 'package:medi_citas/features/doctors/presentation/bloc/doctor_list_state.dart';

class DoctorListBloc extends Bloc<DoctorListEvent, DoctorListState> {
  final GetDoctorsBySpecialty getDoctorsBySpecialty;
  final SearchDoctors searchDoctors;

  Specialty? _currentSpecialty;

  DoctorListBloc({
    required this.getDoctorsBySpecialty,
    required this.searchDoctors,
  }) : super(const DoctorListInitial()) {
    on<SpecialtySelected>(_onSpecialtySelected);
    on<DoctorSearchQueryChanged>(_onSearchQueryChanged);
  }

  Future<void> _onSpecialtySelected(
    SpecialtySelected event,
    Emitter<DoctorListState> emit,
  ) async {
    _currentSpecialty = event.specialty;
    emit(const DoctorListLoading());

    final result = await getDoctorsBySpecialty(event.specialty);

    result.fold(
      (failure) => emit(DoctorListError(message: failure.message)),
      (doctors) {
        if (doctors.isEmpty) {
          emit(DoctorListEmpty(specialty: event.specialty));
        } else {
          emit(DoctorListLoaded(
            doctors: doctors,
            specialty: event.specialty,
          ));
        }
      },
    );
  }

  Future<void> _onSearchQueryChanged(
    DoctorSearchQueryChanged event,
    Emitter<DoctorListState> emit,
  ) async {
    if (_currentSpecialty == null) return;

    if (event.query.isEmpty) {
      add(SpecialtySelected(_currentSpecialty!));
      return;
    }

    emit(const DoctorListLoading());

    final result = await searchDoctors(
      event.query,
      specialty: _currentSpecialty,
    );

    result.fold(
      (failure) => emit(DoctorListError(message: failure.message)),
      (doctors) {
        if (doctors.isEmpty) {
          emit(DoctorListEmpty(specialty: _currentSpecialty!));
        } else {
          emit(DoctorListLoaded(
            doctors: doctors,
            specialty: _currentSpecialty!,
            searchQuery: event.query,
          ));
        }
      },
    );
  }
}
