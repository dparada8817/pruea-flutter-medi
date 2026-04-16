import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/core/utils/cancellation_calculator.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/entities/state_change_record.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';

class CancelAppointment {
  final AppointmentRepository appointmentRepository;

  const CancelAppointment({required this.appointmentRepository});

  Future<Either<Failure, Appointment>> call({
    required String appointmentId,
    DateTime? currentTime,
  }) async {
    final result = await appointmentRepository.getAppointmentById(appointmentId);

    return result.fold(
      Left.new,
      (appointment) async {
        if (!appointment.canCancel) {
          return Left(
            InvalidStateTransitionFailure(
              'No se puede cancelar una cita en estado ${appointment.status.displayName}',
            ),
          );
        }

        final now = currentTime ?? DateTime.now();
        final cancellationResult = calculateCancellationPenalty(
          appointmentTime: appointment.timeSlot.startTime,
          currentTime: now,
          tariffAmount: appointment.tariff.finalAmount,
        );

        if (!cancellationResult.canCancel) {
          return Left(CancellationBlockedFailure(cancellationResult.reason));
        }

        final updatedAppointment = appointment.copyWith(
          status: AppointmentStatus.cancelada,
          stateHistory: [
            ...appointment.stateHistory,
            StateChangeRecord(
              fromStatus: appointment.status,
              toStatus: AppointmentStatus.cancelada,
              changedAt: now,
              reason: cancellationResult.reason,
              penaltyAmount: cancellationResult.penaltyAmount,
            ),
          ],
        );

        return appointmentRepository.updateAppointment(updatedAppointment);
      },
    );
  }
}
