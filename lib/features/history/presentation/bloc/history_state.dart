import 'package:equatable/equatable.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';

sealed class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {
  const HistoryInitial();
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryLoaded extends HistoryState {
  final List<Appointment> appointments;
  final AppointmentFilter? activeFilter;

  const HistoryLoaded({
    required this.appointments,
    this.activeFilter,
  });

  @override
  List<Object?> get props => [appointments, activeFilter];
}

class HistoryEmpty extends HistoryState {
  final AppointmentFilter? activeFilter;

  const HistoryEmpty({this.activeFilter});

  @override
  List<Object?> get props => [activeFilter];
}

class HistoryError extends HistoryState {
  final String message;

  const HistoryError({required this.message});

  @override
  List<Object?> get props => [message];
}
