import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/core/utils/conflict_validator.dart';
import 'package:medi_citas/core/utils/tariff_calculator.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/entities/state_change_record.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';
import 'package:medi_citas/features/appointments/domain/entities/time_slot.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';

class ScheduleAppointment {
  final AppointmentRepository appointmentRepository;

  const ScheduleAppointment({required this.appointmentRepository});

  Future<Either<Failure, Appointment>> call({
    required String patientId,
    required Doctor doctor,
    required DateTime slotStart,
  }) async {
    final slotEnd = slotStart.add(
      Duration(minutes: doctor.specialty.durationMinutes),
    );

    // Check patient conflicts
    final patientAppts = await appointmentRepository
        .getAppointmentsByPatient(patientId);
    final patientSlots = patientAppts.fold(
      (_) => <SlotInfo>[],
      (appts) => appts
          .where((a) => !a.status.isTerminal)
          .map((a) => SlotInfo(start: a.timeSlot.startTime, end: a.timeSlot.endTime))
          .toList(),
    );

    if (hasPatientConflict(
      proposedStart: slotStart,
      proposedEnd: slotEnd,
      patientAppointments: patientSlots,
    )) {
      return const Left(
        ConflictFailure('Ya tienes una cita en este horario'),
      );
    }

    // Check doctor conflicts
    final doctorAppts = await appointmentRepository
        .getAppointmentsByDoctor(doctor.id, date: slotStart);
    final doctorSlots = doctorAppts.fold(
      (_) => <SlotInfo>[],
      (appts) => appts
          .where((a) => !a.status.isTerminal)
          .map((a) => SlotInfo(start: a.timeSlot.startTime, end: a.timeSlot.endTime))
          .toList(),
    );

    if (hasDoctorConflict(
      proposedStart: slotStart,
      proposedEnd: slotEnd,
      doctorAppointments: doctorSlots,
    )) {
      return const Left(
        ConflictFailure('El médico no está disponible en este horario'),
      );
    }

    // Calculate tariff
    final hasFollowUpResult =
        await appointmentRepository.hasCompletedAppointmentWithDoctor(
      patientId: patientId,
      doctorId: doctor.id,
      withinLast: const Duration(days: 30),
    );
    final hasFollowUp = hasFollowUpResult.fold((_) => false, (v) => v);

    final tariffResult = calculateTariff(
      specialty: doctor.specialty,
      appointmentHour: slotStart.hour,
      hasFollowUp: hasFollowUp,
    );

    final now = DateTime.now();
    final appointment = Appointment(
      id: 'APT-${now.millisecondsSinceEpoch}',
      patientId: patientId,
      doctor: doctor,
      timeSlot: TimeSlot(startTime: slotStart, endTime: slotEnd),
      tariff: Tariff(
        baseTariff: tariffResult.baseTariff,
        slotType: tariffResult.slotType,
        multiplier: tariffResult.multiplier,
        subtotal: tariffResult.subtotal,
        followUpApplied: tariffResult.followUpApplied,
        discount: tariffResult.discount,
        finalAmount: tariffResult.finalAmount,
      ),
      status: AppointmentStatus.agendada,
      stateHistory: [
        StateChangeRecord(
          fromStatus: AppointmentStatus.agendada,
          toStatus: AppointmentStatus.agendada,
          changedAt: now,
          reason: 'Cita agendada',
        ),
      ],
      createdAt: now,
    );

    return appointmentRepository.createAppointment(appointment);
  }
}
