import 'package:equatable/equatable.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';

sealed class ReschedulingState extends Equatable {
  const ReschedulingState();

  @override
  List<Object?> get props => [];
}

class ReschedulingInitial extends ReschedulingState {
  const ReschedulingInitial();
}

class ReschedulingLoading extends ReschedulingState {
  const ReschedulingLoading();
}

class ReschedulingDateSelection extends ReschedulingState {
  final Appointment appointment;
  final int remainingReschedules;

  const ReschedulingDateSelection({
    required this.appointment,
    required this.remainingReschedules,
  });

  @override
  List<Object?> get props => [appointment, remainingReschedules];
}

class ReschedulingSlotsLoaded extends ReschedulingState {
  final Appointment appointment;
  final DateTime newDate;
  final List<DateTime> availableSlots;

  const ReschedulingSlotsLoaded({
    required this.appointment,
    required this.newDate,
    required this.availableSlots,
  });

  @override
  List<Object?> get props => [appointment, newDate, availableSlots];
}

class ReschedulingConfirmation extends ReschedulingState {
  final Appointment originalAppointment;
  final DateTime newSlotStart;
  final Tariff newTariff;

  const ReschedulingConfirmation({
    required this.originalAppointment,
    required this.newSlotStart,
    required this.newTariff,
  });

  @override
  List<Object?> get props => [originalAppointment, newSlotStart, newTariff];
}

class ReschedulingProcessing extends ReschedulingState {
  const ReschedulingProcessing();
}

class ReschedulingSuccess extends ReschedulingState {
  final Appointment updatedAppointment;

  const ReschedulingSuccess({required this.updatedAppointment});

  @override
  List<Object?> get props => [updatedAppointment];
}

class ReschedulingLimitReached extends ReschedulingState {
  const ReschedulingLimitReached();
}

class ReschedulingError extends ReschedulingState {
  final String message;

  const ReschedulingError({required this.message});

  @override
  List<Object?> get props => [message];
}
