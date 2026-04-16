import 'package:equatable/equatable.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';

sealed class CancellationState extends Equatable {
  const CancellationState();

  @override
  List<Object?> get props => [];
}

class CancellationInitial extends CancellationState {
  const CancellationInitial();
}

class CancellationLoading extends CancellationState {
  const CancellationLoading();
}

class CancellationPreview extends CancellationState {
  final Appointment appointment;
  final double penaltyAmount;
  final double penaltyPercentage;
  final bool canCancel;
  final String reason;

  const CancellationPreview({
    required this.appointment,
    required this.penaltyAmount,
    required this.penaltyPercentage,
    required this.canCancel,
    required this.reason,
  });

  @override
  List<Object?> get props => [
        appointment,
        penaltyAmount,
        penaltyPercentage,
        canCancel,
        reason,
      ];
}

class CancellationProcessing extends CancellationState {
  const CancellationProcessing();
}

class CancellationSuccess extends CancellationState {
  final double penaltyCharged;

  const CancellationSuccess({required this.penaltyCharged});

  @override
  List<Object?> get props => [penaltyCharged];
}

class CancellationError extends CancellationState {
  final String message;

  const CancellationError({required this.message});

  @override
  List<Object?> get props => [message];
}
