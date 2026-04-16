import 'package:equatable/equatable.dart';
import 'package:medi_citas/core/enums/specialty.dart';

class Doctor extends Equatable {
  final String id;
  final String fullName;
  final Specialty specialty;
  final double rating;
  final int maxAppointmentsPerDay;

  const Doctor({
    required this.id,
    required this.fullName,
    required this.specialty,
    required this.rating,
    required this.maxAppointmentsPerDay,
  });

  @override
  List<Object?> get props => [id, fullName, specialty, rating, maxAppointmentsPerDay];
}
