import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';

class GetPatientAppointments {
  final AppointmentRepository appointmentRepository;

  const GetPatientAppointments({required this.appointmentRepository});

  Future<Either<Failure, List<Appointment>>> call({
    required String patientId,
    AppointmentFilter? filter,
  }) async {
    return appointmentRepository.getAppointmentsByPatient(
      patientId,
      filter: filter,
    );
  }
}
