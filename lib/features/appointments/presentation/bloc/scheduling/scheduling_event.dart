import 'package:equatable/equatable.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';

sealed class SchedulingEvent extends Equatable {
  const SchedulingEvent();

  @override
  List<Object?> get props => [];
}

class SchedulingStarted extends SchedulingEvent {
  final Doctor doctor;
  final DateTime? preselectedSlot;

  const SchedulingStarted({required this.doctor, this.preselectedSlot});

  @override
  List<Object?> get props => [doctor, preselectedSlot];
}

class SchedulingDateSelected extends SchedulingEvent {
  final DateTime date;

  const SchedulingDateSelected(this.date);

  @override
  List<Object?> get props => [date];
}

class SchedulingSlotSelected extends SchedulingEvent {
  final DateTime slotStart;

  const SchedulingSlotSelected(this.slotStart);

  @override
  List<Object?> get props => [slotStart];
}

class SchedulingConfirmed extends SchedulingEvent {
  const SchedulingConfirmed();
}
