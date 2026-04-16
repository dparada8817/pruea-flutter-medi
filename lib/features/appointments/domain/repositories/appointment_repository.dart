import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';

class AppointmentFilter {
  final AppointmentStatus? status;
  final Specialty? specialty;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  const AppointmentFilter({
    this.status,
    this.specialty,
    this.dateFrom,
    this.dateTo,
  });
}

abstract class AppointmentRepository {
  Future<Either<Failure, List<Appointment>>> getAppointmentsByPatient(
    String patientId, {
    AppointmentFilter? filter,
  });

  Future<Either<Failure, List<Appointment>>> getAppointmentsByDoctor(
    String doctorId, {
    DateTime? date,
  });

  Future<Either<Failure, Appointment>> getAppointmentById(String appointmentId);

  Future<Either<Failure, Appointment>> createAppointment(
    Appointment appointment,
  );

  Future<Either<Failure, Appointment>> updateAppointment(
    Appointment appointment,
  );

  Future<Either<Failure, bool>> hasCompletedAppointmentWithDoctor({
    required String patientId,
    required String doctorId,
    required Duration withinLast,
  });
}
