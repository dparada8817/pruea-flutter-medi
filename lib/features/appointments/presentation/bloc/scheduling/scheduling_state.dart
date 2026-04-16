import 'package:equatable/equatable.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';

sealed class SchedulingState extends Equatable {
  const SchedulingState();

  @override
  List<Object?> get props => [];
}

class SchedulingInitial extends SchedulingState {
  const SchedulingInitial();
}

class SchedulingDateSelection extends SchedulingState {
  final Doctor doctor;

  const SchedulingDateSelection({required this.doctor});

  @override
  List<Object?> get props => [doctor];
}

class SchedulingSlotsLoading extends SchedulingState {
  final Doctor doctor;
  final DateTime date;

  const SchedulingSlotsLoading({required this.doctor, required this.date});

  @override
  List<Object?> get props => [doctor, date];
}

class SchedulingSlotsLoaded extends SchedulingState {
  final Doctor doctor;
  final DateTime date;
  final List<DateTime> availableSlots;

  const SchedulingSlotsLoaded({
    required this.doctor,
    required this.date,
    required this.availableSlots,
  });

  @override
  List<Object?> get props => [doctor, date, availableSlots];
}

class SchedulingConfirmation extends SchedulingState {
  final Doctor doctor;
  final DateTime slotStart;
  final Tariff tariff;

  const SchedulingConfirmation({
    required this.doctor,
    required this.slotStart,
    required this.tariff,
  });

  @override
  List<Object?> get props => [doctor, slotStart, tariff];
}

class SchedulingProcessing extends SchedulingState {
  const SchedulingProcessing();
}

class SchedulingSuccess extends SchedulingState {
  final Appointment appointment;

  const SchedulingSuccess({required this.appointment});

  @override
  List<Object?> get props => [appointment];
}

class SchedulingError extends SchedulingState {
  final String message;
  final Doctor? doctor;
  final DateTime? date;

  const SchedulingError({
    required this.message,
    this.doctor,
    this.date,
  });

  @override
  List<Object?> get props => [message, doctor, date];
}
