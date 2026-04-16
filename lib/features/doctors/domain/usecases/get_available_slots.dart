import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/core/utils/date_utils.dart' as app_date_utils;
import 'package:medi_citas/core/utils/conflict_validator.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';

class GetAvailableSlots {
  final AppointmentRepository appointmentRepository;

  const GetAvailableSlots({required this.appointmentRepository});

  Future<Either<Failure, List<DateTime>>> call({
    required Doctor doctor,
    required DateTime date,
    String? excludeAppointmentId,
  }) async {
    if (!app_date_utils.isBusinessDay(date)) {
      return const Right([]);
    }

    final allSlots = app_date_utils.generateTimeSlots(
      date: date,
      specialty: doctor.specialty,
    );

    final appointmentsResult = await appointmentRepository
        .getAppointmentsByDoctor(doctor.id, date: date);

    return appointmentsResult.fold(
      Left.new,
      (appointments) {
        final doctorAppointments = appointments
            .where((a) =>
                !a.status.isTerminal &&
                a.id != excludeAppointmentId)
            .map(
              (a) => SlotInfo(
                start: a.timeSlot.startTime,
                end: a.timeSlot.endTime,
              ),
            )
            .toList();

        final now = DateTime.now();
        final available = allSlots.where((slot) {
          final slotEnd = slot.add(
            Duration(minutes: doctor.specialty.durationMinutes),
          );

          final hasConflict = hasDoctorConflict(
            proposedStart: slot,
            proposedEnd: slotEnd,
            doctorAppointments: doctorAppointments,
          );

          return !hasConflict && slot.isAfter(now);
        }).toList();

        return Right(available);
      },
    );
  }
}
