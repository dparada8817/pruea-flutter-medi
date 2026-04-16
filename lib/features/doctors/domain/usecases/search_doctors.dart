import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/core/utils/date_utils.dart' as app_date_utils;
import 'package:medi_citas/core/utils/conflict_validator.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor_availability.dart';
import 'package:medi_citas/features/doctors/domain/repositories/doctor_repository.dart';

class SearchDoctors {
  final DoctorRepository doctorRepository;
  final AppointmentRepository appointmentRepository;

  const SearchDoctors({
    required this.doctorRepository,
    required this.appointmentRepository,
  });

  Future<Either<Failure, List<DoctorAvailability>>> call(
    String query, {
    Specialty? specialty,
  }) async {
    final result = await doctorRepository.searchDoctorsByName(
      query,
      specialty: specialty,
    );

    return result.fold(
      Left.new,
      (doctors) async {
        final availabilities = <DoctorAvailability>[];
        for (final doctor in doctors) {
          final slots = await _getNextAvailableSlots(doctor, 3);
          availabilities.add(
            DoctorAvailability(doctor: doctor, nextAvailableSlots: slots),
          );
        }
        return Right(availabilities);
      },
    );
  }

  Future<List<DateTime>> _getNextAvailableSlots(
    Doctor doctor,
    int count,
  ) async {
    final availableSlots = <DateTime>[];
    final now = DateTime.now();
    final businessDays = app_date_utils.getNextBusinessDays(14, from: now);

    for (final day in businessDays) {
      if (availableSlots.length >= count) break;

      final allSlots = app_date_utils.generateTimeSlots(
        date: day,
        specialty: doctor.specialty,
      );

      final appointmentsResult = await appointmentRepository
          .getAppointmentsByDoctor(doctor.id, date: day);

      final doctorAppointments = appointmentsResult.fold(
        (_) => <SlotInfo>[],
        (appointments) => appointments
            .where((a) => !a.status.isTerminal)
            .map(
              (a) => SlotInfo(
                start: a.timeSlot.startTime,
                end: a.timeSlot.endTime,
              ),
            )
            .toList(),
      );

      for (final slot in allSlots) {
        if (availableSlots.length >= count) break;

        final slotEnd = slot.add(
          Duration(minutes: doctor.specialty.durationMinutes),
        );

        final hasConflict = hasDoctorConflict(
          proposedStart: slot,
          proposedEnd: slotEnd,
          doctorAppointments: doctorAppointments,
        );

        if (!hasConflict && slot.isAfter(now)) {
          availableSlots.add(slot);
        }
      }
    }

    return availableSlots;
  }
}
