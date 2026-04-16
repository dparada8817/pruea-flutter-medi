import 'package:equatable/equatable.dart';

sealed class CancellationEvent extends Equatable {
  const CancellationEvent();

  @override
  List<Object?> get props => [];
}

class CancellationRequested extends CancellationEvent {
  final String appointmentId;

  const CancellationRequested({required this.appointmentId});

  @override
  List<Object?> get props => [appointmentId];
}

class CancellationConfirmed extends CancellationEvent {
  const CancellationConfirmed();
}
