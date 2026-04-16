import 'package:equatable/equatable.dart';
import 'package:medi_citas/core/enums/time_slot_type.dart';

class Tariff extends Equatable {
  final int baseTariff;
  final TimeSlotType slotType;
  final double multiplier;
  final double subtotal;
  final bool followUpApplied;
  final double discount;
  final double finalAmount;

  const Tariff({
    required this.baseTariff,
    required this.slotType,
    required this.multiplier,
    required this.subtotal,
    required this.followUpApplied,
    required this.discount,
    required this.finalAmount,
  });

  @override
  List<Object?> get props => [
        baseTariff,
        slotType,
        multiplier,
        subtotal,
        followUpApplied,
        discount,
        finalAmount,
      ];
}
