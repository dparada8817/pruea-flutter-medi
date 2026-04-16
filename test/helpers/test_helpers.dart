import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/enums/time_slot_type.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';
import 'package:medi_citas/features/appointments/domain/entities/time_slot.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor_availability.dart';

Doctor createDoctor({
  String id = 'M01',
  String fullName = 'Dra. Ana López',
  Specialty specialty = Specialty.cardiologia,
  double rating = 4.8,
  int maxAppointmentsPerDay = 12,
}) {
  return Doctor(
    id: id,
    fullName: fullName,
    specialty: specialty,
    rating: rating,
    maxAppointmentsPerDay: maxAppointmentsPerDay,
  );
}

TimeSlot createTimeSlot({
  DateTime? startTime,
  int durationMinutes = 45,
}) {
  final start = startTime ?? DateTime(2026, 4, 20, 10, 0);
  return TimeSlot(
    startTime: start,
    endTime: start.add(Duration(minutes: durationMinutes)),
  );
}

Tariff createTariff({
  int baseTariff = 85000,
  TimeSlotType slotType = TimeSlotType.regular,
  double multiplier = 1.0,
  double? subtotal,
  bool followUpApplied = false,
  double discount = 0,
  double? finalAmount,
}) {
  final sub = subtotal ?? baseTariff * multiplier;
  return Tariff(
    baseTariff: baseTariff,
    slotType: slotType,
    multiplier: multiplier,
    subtotal: sub,
    followUpApplied: followUpApplied,
    discount: discount,
    finalAmount: finalAmount ?? sub - discount,
  );
}

Appointment createAppointment({
  String id = 'A01',
  String patientId = 'P01',
  Doctor? doctor,
  TimeSlot? timeSlot,
  Tariff? tariff,
  AppointmentStatus status = AppointmentStatus.agendada,
  int rescheduleCount = 0,
  DateTime? createdAt,
}) {
  return Appointment(
    id: id,
    patientId: patientId,
    doctor: doctor ?? createDoctor(),
    timeSlot: timeSlot ?? createTimeSlot(),
    tariff: tariff ?? createTariff(),
    status: status,
    rescheduleCount: rescheduleCount,
    createdAt: createdAt ?? DateTime(2026, 4, 18),
  );
}

DoctorAvailability createDoctorAvailability({
  Doctor? doctor,
  List<DateTime>? nextAvailableSlots,
}) {
  return DoctorAvailability(
    doctor: doctor ?? createDoctor(),
    nextAvailableSlots: nextAvailableSlots ??
        [
          DateTime(2026, 4, 20, 10, 0),
          DateTime(2026, 4, 20, 11, 0),
          DateTime(2026, 4, 20, 14, 0),
        ],
  );
}
