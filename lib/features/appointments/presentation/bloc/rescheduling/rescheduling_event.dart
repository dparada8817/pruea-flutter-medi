import 'package:equatable/equatable.dart';

sealed class ReschedulingEvent extends Equatable {
  const ReschedulingEvent();

  @override
  List<Object?> get props => [];
}

class ReschedulingStarted extends ReschedulingEvent {
  final String appointmentId;

  const ReschedulingStarted({required this.appointmentId});

  @override
  List<Object?> get props => [appointmentId];
}

class ReschedulingDateSelected extends ReschedulingEvent {
  final DateTime newDate;

  const ReschedulingDateSelected(this.newDate);

  @override
  List<Object?> get props => [newDate];
}

class ReschedulingSlotSelected extends ReschedulingEvent {
  final DateTime newSlotStart;

  const ReschedulingSlotSelected(this.newSlotStart);

  @override
  List<Object?> get props => [newSlotStart];
}

class ReschedulingConfirmed extends ReschedulingEvent {
  const ReschedulingConfirmed();
}
