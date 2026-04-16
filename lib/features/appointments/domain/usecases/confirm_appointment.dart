import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/entities/state_change_record.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';

class ConfirmAppointment {
  final AppointmentRepository appointmentRepository;

  const ConfirmAppointment({required this.appointmentRepository});

  Future<Either<Failure, Appointment>> call({
    required String appointmentId,
  }) async {
    final result = await appointmentRepository.getAppointmentById(appointmentId);

    return result.fold(
      Left.new,
      (appointment) async {
        if (!appointment.canConfirm) {
          return Left(
            InvalidStateTransitionFailure(
              'Solo se pueden confirmar citas en estado Agendada',
            ),
          );
        }

        final now = DateTime.now();
        final updatedAppointment = appointment.copyWith(
          status: AppointmentStatus.confirmada,
          stateHistory: [
            ...appointment.stateHistory,
            StateChangeRecord(
              fromStatus: AppointmentStatus.agendada,
              toStatus: AppointmentStatus.confirmada,
              changedAt: now,
              reason: 'Confirmada por el paciente',
            ),
          ],
        );

        return appointmentRepository.updateAppointment(updatedAppointment);
      },
    );
  }
}
