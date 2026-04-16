import 'package:equatable/equatable.dart';
import 'package:medi_citas/core/enums/time_slot_type.dart';

class TimeSlot extends Equatable {
  final DateTime startTime;
  final DateTime endTime;

  const TimeSlot({
    required this.startTime,
    required this.endTime,
  });

  TimeSlotType get type => TimeSlotType.fromHour(startTime.hour);

  Duration get duration => endTime.difference(startTime);

  @override
  List<Object?> get props => [startTime, endTime];
}
