import 'package:equatable/equatable.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/features/appointments/domain/entities/state_change_record.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';
import 'package:medi_citas/features/appointments/domain/entities/time_slot.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';

class Appointment extends Equatable {
  final String id;
  final String patientId;
  final Doctor doctor;
  final TimeSlot timeSlot;
  final Tariff tariff;
  final AppointmentStatus status;
  final int rescheduleCount;
  final List<StateChangeRecord> stateHistory;
  final DateTime createdAt;

  const Appointment({
    required this.id,
    required this.patientId,
    required this.doctor,
    required this.timeSlot,
    required this.tariff,
    required this.status,
    this.rescheduleCount = 0,
    this.stateHistory = const [],
    required this.createdAt,
  });

  bool get canReschedule =>
      rescheduleCount < 2 && !status.isTerminal;

  bool get canCancel => status.isCancellable;

  bool get canConfirm => status == AppointmentStatus.agendada;

  Appointment copyWith({
    String? id,
    String? patientId,
    Doctor? doctor,
    TimeSlot? timeSlot,
    Tariff? tariff,
    AppointmentStatus? status,
    int? rescheduleCount,
    List<StateChangeRecord>? stateHistory,
    DateTime? createdAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      doctor: doctor ?? this.doctor,
      timeSlot: timeSlot ?? this.timeSlot,
      tariff: tariff ?? this.tariff,
      status: status ?? this.status,
      rescheduleCount: rescheduleCount ?? this.rescheduleCount,
      stateHistory: stateHistory ?? this.stateHistory,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        patientId,
        doctor,
        timeSlot,
        tariff,
        status,
        rescheduleCount,
        stateHistory,
        createdAt,
      ];
}
