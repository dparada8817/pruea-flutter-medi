import 'package:equatable/equatable.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';

class DoctorAvailability extends Equatable {
  final Doctor doctor;
  final List<DateTime> nextAvailableSlots;

  const DoctorAvailability({
    required this.doctor,
    required this.nextAvailableSlots,
  });

  @override
  List<Object?> get props => [doctor, nextAvailableSlots];
}
