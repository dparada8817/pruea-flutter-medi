import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/enums/time_slot_type.dart';

class TariffResult {
  final int baseTariff;
  final TimeSlotType slotType;
  final double multiplier;
  final double subtotal;
  final bool followUpApplied;
  final double discount;
  final double finalAmount;

  const TariffResult({
    required this.baseTariff,
    required this.slotType,
    required this.multiplier,
    required this.subtotal,
    required this.followUpApplied,
    required this.discount,
    required this.finalAmount,
  });
}

TariffResult calculateTariff({
  required Specialty specialty,
  required int appointmentHour,
  required bool hasFollowUp,
}) {
  final baseTariff = specialty.baseTariff;
  final slotType = TimeSlotType.fromHour(appointmentHour);
  final multiplier = slotType.multiplier;
  final subtotal = baseTariff * multiplier;
  final discount = hasFollowUp ? subtotal * 0.15 : 0.0;
  final finalAmount = subtotal - discount;

  return TariffResult(
    baseTariff: baseTariff,
    slotType: slotType,
    multiplier: multiplier,
    subtotal: subtotal,
    followUpApplied: hasFollowUp,
    discount: discount,
    finalAmount: finalAmount,
  );
}
