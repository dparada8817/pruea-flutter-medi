import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/core/utils/tariff_calculator.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';

class CalculateAppointmentTariff {
  final AppointmentRepository appointmentRepository;

  const CalculateAppointmentTariff({required this.appointmentRepository});

  Future<Either<Failure, Tariff>> call({
    required Specialty specialty,
    required int appointmentHour,
    required String patientId,
    required String doctorId,
  }) async {
    final hasFollowUpResult =
        await appointmentRepository.hasCompletedAppointmentWithDoctor(
      patientId: patientId,
      doctorId: doctorId,
      withinLast: const Duration(days: 30),
    );

    final hasFollowUp = hasFollowUpResult.fold((_) => false, (v) => v);

    final result = calculateTariff(
      specialty: specialty,
      appointmentHour: appointmentHour,
      hasFollowUp: hasFollowUp,
    );

    return Right(
      Tariff(
        baseTariff: result.baseTariff,
        slotType: result.slotType,
        multiplier: result.multiplier,
        subtotal: result.subtotal,
        followUpApplied: result.followUpApplied,
        discount: result.discount,
        finalAmount: result.finalAmount,
      ),
    );
  }
}
