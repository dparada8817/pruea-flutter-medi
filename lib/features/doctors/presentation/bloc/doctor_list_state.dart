import 'package:equatable/equatable.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor_availability.dart';

sealed class DoctorListState extends Equatable {
  const DoctorListState();

  @override
  List<Object?> get props => [];
}

class DoctorListInitial extends DoctorListState {
  const DoctorListInitial();
}

class DoctorListLoading extends DoctorListState {
  const DoctorListLoading();
}

class DoctorListLoaded extends DoctorListState {
  final List<DoctorAvailability> doctors;
  final Specialty specialty;
  final String searchQuery;

  const DoctorListLoaded({
    required this.doctors,
    required this.specialty,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [doctors, specialty, searchQuery];
}

class DoctorListEmpty extends DoctorListState {
  final Specialty specialty;

  const DoctorListEmpty({required this.specialty});

  @override
  List<Object?> get props => [specialty];
}

class DoctorListError extends DoctorListState {
  final String message;

  const DoctorListError({required this.message});

  @override
  List<Object?> get props => [message];
}
