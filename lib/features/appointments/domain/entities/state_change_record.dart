import 'package:equatable/equatable.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';

class StateChangeRecord extends Equatable {
  final AppointmentStatus fromStatus;
  final AppointmentStatus toStatus;
  final DateTime changedAt;
  final String? reason;
  final double? penaltyAmount;

  const StateChangeRecord({
    required this.fromStatus,
    required this.toStatus,
    required this.changedAt,
    this.reason,
    this.penaltyAmount,
  });

  @override
  List<Object?> get props => [fromStatus, toStatus, changedAt, reason, penaltyAmount];
}
