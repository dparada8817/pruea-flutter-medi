import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/appointments/data/datasources/appointment_local_datasource.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentLocalDatasource datasource;

  const AppointmentRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, List<Appointment>>> getAppointmentsByPatient(
    String patientId, {
    AppointmentFilter? filter,
  }) async {
    return Right(datasource.getByPatient(patientId, filter: filter));
  }

  @override
  Future<Either<Failure, List<Appointment>>> getAppointmentsByDoctor(
    String doctorId, {
    DateTime? date,
  }) async {
    return Right(datasource.getByDoctor(doctorId, date: date));
  }

  @override
  Future<Either<Failure, Appointment>> getAppointmentById(
    String appointmentId,
  ) async {
    final appointment = datasource.getById(appointmentId);
    if (appointment == null) {
      return const Left(NotFoundFailure('Cita no encontrada'));
    }
    return Right(appointment);
  }

  @override
  Future<Either<Failure, Appointment>> createAppointment(
    Appointment appointment,
  ) async {
    return Right(datasource.create(appointment));
  }

  @override
  Future<Either<Failure, Appointment>> updateAppointment(
    Appointment appointment,
  ) async {
    return Right(datasource.update(appointment));
  }

  @override
  Future<Either<Failure, bool>> hasCompletedAppointmentWithDoctor({
    required String patientId,
    required String doctorId,
    required Duration withinLast,
  }) async {
    return Right(
      datasource.hasCompletedWithDoctor(
        patientId: patientId,
        doctorId: doctorId,
        withinLast: withinLast,
      ),
    );
  }
}
