import 'package:equatable/equatable.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

class HistoryLoadRequested extends HistoryEvent {
  const HistoryLoadRequested();
}

class HistoryFilterChanged extends HistoryEvent {
  final AppointmentFilter filter;

  const HistoryFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}

class HistoryFilterCleared extends HistoryEvent {
  const HistoryFilterCleared();
}

class HistoryAppointmentConfirmed extends HistoryEvent {
  final String appointmentId;

  const HistoryAppointmentConfirmed(this.appointmentId);

  @override
  List<Object?> get props => [appointmentId];
}
