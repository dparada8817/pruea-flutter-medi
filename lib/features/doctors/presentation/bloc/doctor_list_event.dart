import 'package:equatable/equatable.dart';
import 'package:medi_citas/core/enums/specialty.dart';

sealed class DoctorListEvent extends Equatable {
  const DoctorListEvent();

  @override
  List<Object?> get props => [];
}

class SpecialtySelected extends DoctorListEvent {
  final Specialty specialty;

  const SpecialtySelected(this.specialty);

  @override
  List<Object?> get props => [specialty];
}

class DoctorSearchQueryChanged extends DoctorListEvent {
  final String query;

  const DoctorSearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}
