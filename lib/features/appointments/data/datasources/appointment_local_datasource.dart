import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/enums/time_slot_type.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/entities/state_change_record.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';
import 'package:medi_citas/features/appointments/domain/entities/time_slot.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/doctors/data/datasources/doctor_local_datasource.dart';

class AppointmentLocalDatasource {
  final List<Appointment> _appointments = [];
  final DoctorLocalDatasource _doctorDatasource;

  AppointmentLocalDatasource({required DoctorLocalDatasource doctorDatasource})
      : _doctorDatasource = doctorDatasource {
    _seedData();
  }

  void _seedData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final doctors = _doctorDatasource.getAllDoctors();

    final draLopez = doctors.firstWhere((d) => d.id == 'M01');
    final drRuiz = doctors.firstWhere((d) => d.id == 'M02');
    final draTorres = doctors.firstWhere((d) => d.id == 'M03');
    final drPatel = doctors.firstWhere((d) => d.id == 'M04');
    final draSanchez = doctors.firstWhere((d) => d.id == 'M05');
    final drMoreno = doctors.firstWhere((d) => d.id == 'M06');
    final draHerrera = doctors.firstWhere((d) => d.id == 'M07');
    final draDiaz = doctors.firstWhere((d) => d.id == 'M08');

    _appointments.addAll([
      // A01: Completada ayer con Dra. López — habilita descuento de seguimiento
      Appointment(
        id: 'A01',
        patientId: 'P01',
        doctor: draLopez,
        timeSlot: TimeSlot(
          startTime: today.subtract(const Duration(days: 1)).add(const Duration(hours: 10)),
          endTime: today.subtract(const Duration(days: 1)).add(const Duration(hours: 10, minutes: 45)),
        ),
        tariff: const Tariff(
          baseTariff: 85000,
          slotType: TimeSlotType.regular,
          multiplier: 1.0,
          subtotal: 85000,
          followUpApplied: false,
          discount: 0,
          finalAmount: 85000,
        ),
        status: AppointmentStatus.completada,
        stateHistory: [
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 3)),
            reason: 'Cita agendada',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.confirmada,
            changedAt: today.subtract(const Duration(days: 2)),
            reason: 'Confirmada por el paciente',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.confirmada,
            toStatus: AppointmentStatus.enCurso,
            changedAt: today.subtract(const Duration(days: 1)).add(const Duration(hours: 10)),
            reason: 'Cita iniciada',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.enCurso,
            toStatus: AppointmentStatus.completada,
            changedAt: today.subtract(const Duration(days: 1)).add(const Duration(hours: 10, minutes: 45)),
            reason: 'Cita completada',
          ),
        ],
        createdAt: today.subtract(const Duration(days: 3)),
      ),

      // A02: Agendada mañana — puede confirmar, cancelar, reprogramar
      Appointment(
        id: 'A02',
        patientId: 'P01',
        doctor: drRuiz,
        timeSlot: TimeSlot(
          startTime: today.add(const Duration(days: 1, hours: 10)),
          endTime: today.add(const Duration(days: 1, hours: 10, minutes: 30)),
        ),
        tariff: const Tariff(
          baseTariff: 50000,
          slotType: TimeSlotType.regular,
          multiplier: 1.0,
          subtotal: 50000,
          followUpApplied: false,
          discount: 0,
          finalAmount: 50000,
        ),
        status: AppointmentStatus.agendada,
        stateHistory: [
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today,
            reason: 'Cita agendada',
          ),
        ],
        createdAt: today,
      ),

      // A03: Confirmada mañana — puede cancelar con penalización
      Appointment(
        id: 'A03',
        patientId: 'P01',
        doctor: draTorres,
        timeSlot: TimeSlot(
          startTime: today.add(const Duration(days: 1, hours: 15)),
          endTime: today.add(const Duration(days: 1, hours: 15, minutes: 30)),
        ),
        tariff: const Tariff(
          baseTariff: 70000,
          slotType: TimeSlotType.regular,
          multiplier: 1.0,
          subtotal: 70000,
          followUpApplied: false,
          discount: 0,
          finalAmount: 70000,
        ),
        status: AppointmentStatus.confirmada,
        stateHistory: [
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 1)),
            reason: 'Cita agendada',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.confirmada,
            changedAt: today,
            reason: 'Confirmada por el paciente',
          ),
        ],
        createdAt: today.subtract(const Duration(days: 1)),
      ),

      // A04: Cancelada la semana pasada — terminal, aparece en historial
      Appointment(
        id: 'A04',
        patientId: 'P01',
        doctor: draSanchez,
        timeSlot: TimeSlot(
          startTime: today.subtract(const Duration(days: 5)).add(const Duration(hours: 9)),
          endTime: today.subtract(const Duration(days: 5)).add(const Duration(hours: 9, minutes: 45)),
        ),
        tariff: const Tariff(
          baseTariff: 80000,
          slotType: TimeSlotType.regular,
          multiplier: 1.0,
          subtotal: 80000,
          followUpApplied: false,
          discount: 0,
          finalAmount: 80000,
        ),
        status: AppointmentStatus.cancelada,
        stateHistory: [
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 7)),
            reason: 'Cita agendada',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.cancelada,
            changedAt: today.subtract(const Duration(days: 6)),
            reason: 'Cancelación libre sin penalización',
            penaltyAmount: 0,
          ),
        ],
        createdAt: today.subtract(const Duration(days: 7)),
      ),

      // A05: No asistió hace 3 días — terminal
      Appointment(
        id: 'A05',
        patientId: 'P01',
        doctor: drMoreno,
        timeSlot: TimeSlot(
          startTime: today.subtract(const Duration(days: 3)).add(const Duration(hours: 14)),
          endTime: today.subtract(const Duration(days: 3)).add(const Duration(hours: 15)),
        ),
        tariff: const Tariff(
          baseTariff: 95000,
          slotType: TimeSlotType.regular,
          multiplier: 1.0,
          subtotal: 95000,
          followUpApplied: false,
          discount: 0,
          finalAmount: 95000,
        ),
        status: AppointmentStatus.noAsistio,
        stateHistory: [
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 5)),
            reason: 'Cita agendada',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.confirmada,
            changedAt: today.subtract(const Duration(days: 4)),
            reason: 'Confirmada por el paciente',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.confirmada,
            toStatus: AppointmentStatus.noAsistio,
            changedAt: today.subtract(const Duration(days: 3)).add(const Duration(hours: 14, minutes: 15)),
            reason: 'No se presentó a la cita',
          ),
        ],
        createdAt: today.subtract(const Duration(days: 5)),
      ),

      // A06: Completada hace 2 semanas — historial
      Appointment(
        id: 'A06',
        patientId: 'P01',
        doctor: drRuiz,
        timeSlot: TimeSlot(
          startTime: today.subtract(const Duration(days: 14)).add(const Duration(hours: 11)),
          endTime: today.subtract(const Duration(days: 14)).add(const Duration(hours: 11, minutes: 30)),
        ),
        tariff: const Tariff(
          baseTariff: 50000,
          slotType: TimeSlotType.regular,
          multiplier: 1.0,
          subtotal: 50000,
          followUpApplied: false,
          discount: 0,
          finalAmount: 50000,
        ),
        status: AppointmentStatus.completada,
        stateHistory: [
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 16)),
            reason: 'Cita agendada',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.enCurso,
            toStatus: AppointmentStatus.completada,
            changedAt: today.subtract(const Duration(days: 14)).add(const Duration(hours: 11, minutes: 30)),
            reason: 'Cita completada',
          ),
        ],
        createdAt: today.subtract(const Duration(days: 16)),
      ),

      // A07: Agendada en 3 días, reprogramada 1 vez
      Appointment(
        id: 'A07',
        patientId: 'P01',
        doctor: draDiaz,
        timeSlot: TimeSlot(
          startTime: today.add(const Duration(days: 3, hours: 9)),
          endTime: today.add(const Duration(days: 3, hours: 9, minutes: 45)),
        ),
        tariff: const Tariff(
          baseTariff: 75000,
          slotType: TimeSlotType.regular,
          multiplier: 1.0,
          subtotal: 75000,
          followUpApplied: false,
          discount: 0,
          finalAmount: 75000,
        ),
        status: AppointmentStatus.agendada,
        rescheduleCount: 1,
        stateHistory: [
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 2)),
            reason: 'Cita agendada',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 1)),
            reason: 'Reprogramación 1/2',
          ),
        ],
        createdAt: today.subtract(const Duration(days: 2)),
      ),

      // A08: Agendada en 5 días, reprogramada 2 veces — no se puede reprogramar más
      Appointment(
        id: 'A08',
        patientId: 'P01',
        doctor: draHerrera,
        timeSlot: TimeSlot(
          startTime: today.add(const Duration(days: 5, hours: 16)),
          endTime: today.add(const Duration(days: 5, hours: 16, minutes: 30)),
        ),
        tariff: const Tariff(
          baseTariff: 65000,
          slotType: TimeSlotType.regular,
          multiplier: 1.0,
          subtotal: 65000,
          followUpApplied: false,
          discount: 0,
          finalAmount: 65000,
        ),
        status: AppointmentStatus.agendada,
        rescheduleCount: 2,
        stateHistory: [
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 4)),
            reason: 'Cita agendada',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 3)),
            reason: 'Reprogramación 1/2',
          ),
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today.subtract(const Duration(days: 1)),
            reason: 'Reprogramación 2/2',
          ),
        ],
        createdAt: today.subtract(const Duration(days: 4)),
      ),

      // A09: Agendada mañana temprano (slot TEMPRANA) con Dr. Patel
      Appointment(
        id: 'A09',
        patientId: 'P01',
        doctor: drPatel,
        timeSlot: TimeSlot(
          startTime: today.add(const Duration(days: 2, hours: 7)),
          endTime: today.add(const Duration(days: 2, hours: 7, minutes: 30)),
        ),
        tariff: const Tariff(
          baseTariff: 55000,
          slotType: TimeSlotType.temprana,
          multiplier: 1.2,
          subtotal: 66000,
          followUpApplied: false,
          discount: 0,
          finalAmount: 66000,
        ),
        status: AppointmentStatus.agendada,
        stateHistory: [
          StateChangeRecord(
            fromStatus: AppointmentStatus.agendada,
            toStatus: AppointmentStatus.agendada,
            changedAt: today,
            reason: 'Cita agendada',
          ),
        ],
        createdAt: today,
      ),
    ]);
  }

  List<Appointment> getAll() => List.unmodifiable(_appointments);

  List<Appointment> getByPatient(String patientId, {AppointmentFilter? filter}) {
    var results = _appointments.where((a) => a.patientId == patientId);

    if (filter != null) {
      if (filter.status != null) {
        results = results.where((a) => a.status == filter.status);
      }
      if (filter.specialty != null) {
        results = results.where((a) => a.doctor.specialty == filter.specialty);
      }
      if (filter.dateFrom != null) {
        results = results.where(
          (a) => !a.timeSlot.startTime.isBefore(filter.dateFrom!),
        );
      }
      if (filter.dateTo != null) {
        final endOfDay = DateTime(
          filter.dateTo!.year,
          filter.dateTo!.month,
          filter.dateTo!.day,
          23,
          59,
          59,
        );
        results = results.where(
          (a) => !a.timeSlot.startTime.isAfter(endOfDay),
        );
      }
    }

    final list = results.toList()
      ..sort((a, b) => b.timeSlot.startTime.compareTo(a.timeSlot.startTime));
    return list;
  }

  List<Appointment> getByDoctor(String doctorId, {DateTime? date}) {
    var results = _appointments.where((a) => a.doctor.id == doctorId);

    if (date != null) {
      results = results.where((a) {
        final aDate = a.timeSlot.startTime;
        return aDate.year == date.year &&
            aDate.month == date.month &&
            aDate.day == date.day;
      });
    }

    return results.toList();
  }

  Appointment? getById(String id) {
    try {
      return _appointments.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Appointment create(Appointment appointment) {
    _appointments.add(appointment);
    return appointment;
  }

  Appointment update(Appointment appointment) {
    final index = _appointments.indexWhere((a) => a.id == appointment.id);
    if (index != -1) {
      _appointments[index] = appointment;
    }
    return appointment;
  }

  bool hasCompletedWithDoctor({
    required String patientId,
    required String doctorId,
    required Duration withinLast,
  }) {
    final cutoff = DateTime.now().subtract(withinLast);
    return _appointments.any(
      (a) =>
          a.patientId == patientId &&
          a.doctor.id == doctorId &&
          a.status == AppointmentStatus.completada &&
          a.timeSlot.startTime.isAfter(cutoff),
    );
  }
}
