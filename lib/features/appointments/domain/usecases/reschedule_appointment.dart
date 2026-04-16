import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/core/utils/conflict_validator.dart';
import 'package:medi_citas/core/utils/tariff_calculator.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/entities/state_change_record.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';
import 'package:medi_citas/features/appointments/domain/entities/time_slot.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';

class RescheduleAppointment {
  final AppointmentRepository appointmentRepository;

  const RescheduleAppointment({required this.appointmentRepository});

  Future<Either<Failure, Appointment>> call({
    required String appointmentId,
    required DateTime newSlotStart,
  }) async {
    final result = await appointmentRepository.getAppointmentById(appointmentId);

    return result.fold(
      Left.new,
      (appointment) async {
        if (!appointment.canReschedule) {
          if (appointment.rescheduleCount >= 2) {
            return const Left(
              RescheduleLimitFailure(
                'Se ha alcanzado el límite de 2 reprogramaciones por cita',
              ),
            );
          }
          return Left(
            InvalidStateTransitionFailure(
              'No se puede reprogramar una cita en estado ${appointment.status.displayName}',
            ),
          );
        }

        final doctor = appointment.doctor;
        final newSlotEnd = newSlotStart.add(
          Duration(minutes: doctor.specialty.durationMinutes),
        );

        // Check patient conflicts (excluding this appointment)
        final patientAppts = await appointmentRepository
            .getAppointmentsByPatient(appointment.patientId);
        final patientSlots = patientAppts.fold(
          (_) => <SlotInfo>[],
          (appts) => appts
              .where((a) => !a.status.isTerminal && a.id != appointmentId)
              .map((a) =>
                  SlotInfo(start: a.timeSlot.startTime, end: a.timeSlot.endTime))
              .toList(),
        );

        if (hasPatientConflict(
          proposedStart: newSlotStart,
          proposedEnd: newSlotEnd,
          patientAppointments: patientSlots,
        )) {
          return const Left(
            ConflictFailure('Ya tienes una cita en este horario'),
          );
        }

        // Check doctor conflicts (excluding this appointment)
        final doctorAppts = await appointmentRepository
            .getAppointmentsByDoctor(doctor.id, date: newSlotStart);
        final doctorSlots = doctorAppts.fold(
          (_) => <SlotInfo>[],
          (appts) => appts
              .where((a) => !a.status.isTerminal && a.id != appointmentId)
              .map((a) =>
                  SlotInfo(start: a.timeSlot.startTime, end: a.timeSlot.endTime))
              .toList(),
        );

        if (hasDoctorConflict(
          proposedStart: newSlotStart,
          proposedEnd: newSlotEnd,
          doctorAppointments: doctorSlots,
        )) {
          return const Left(
            ConflictFailure('El médico no está disponible en este horario'),
          );
        }

        // Recalculate tariff
        final hasFollowUpResult =
            await appointmentRepository.hasCompletedAppointmentWithDoctor(
          patientId: appointment.patientId,
          doctorId: doctor.id,
          withinLast: const Duration(days: 30),
        );
        final hasFollowUp = hasFollowUpResult.fold((_) => false, (v) => v);

        final tariffResult = calculateTariff(
          specialty: doctor.specialty,
          appointmentHour: newSlotStart.hour,
          hasFollowUp: hasFollowUp,
        );

        final now = DateTime.now();
        final updatedAppointment = appointment.copyWith(
          timeSlot: TimeSlot(startTime: newSlotStart, endTime: newSlotEnd),
          tariff: Tariff(
            baseTariff: tariffResult.baseTariff,
            slotType: tariffResult.slotType,
            multiplier: tariffResult.multiplier,
            subtotal: tariffResult.subtotal,
            followUpApplied: tariffResult.followUpApplied,
            discount: tariffResult.discount,
            finalAmount: tariffResult.finalAmount,
          ),
          rescheduleCount: appointment.rescheduleCount + 1,
          stateHistory: [
            ...appointment.stateHistory,
            StateChangeRecord(
              fromStatus: appointment.status,
              toStatus: appointment.status,
              changedAt: now,
              reason:
                  'Reprogramación ${appointment.rescheduleCount + 1}/2',
            ),
          ],
        );

        return appointmentRepository.updateAppointment(updatedAppointment);
      },
    );
  }
}
