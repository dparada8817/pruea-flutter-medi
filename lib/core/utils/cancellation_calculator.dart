class CancellationResult {
  final bool canCancel;
  final double penaltyPercentage;
  final double penaltyAmount;
  final String reason;

  const CancellationResult({
    required this.canCancel,
    required this.penaltyPercentage,
    required this.penaltyAmount,
    required this.reason,
  });
}

CancellationResult calculateCancellationPenalty({
  required DateTime appointmentTime,
  required DateTime currentTime,
  required double tariffAmount,
}) {
  final difference = appointmentTime.difference(currentTime);
  final hoursRemaining = difference.inMinutes / 60.0;

  if (hoursRemaining < 0) {
    return const CancellationResult(
      canCancel: false,
      penaltyPercentage: 0,
      penaltyAmount: 0,
      reason: 'La cita ya ha pasado',
    );
  }

  if (hoursRemaining < 2) {
    return const CancellationResult(
      canCancel: false,
      penaltyPercentage: 0,
      penaltyAmount: 0,
      reason:
          'No se permite cancelar con menos de 2 horas de anticipación',
    );
  }

  if (hoursRemaining < 12) {
    final penalty = tariffAmount * 0.50;
    return CancellationResult(
      canCancel: true,
      penaltyPercentage: 50,
      penaltyAmount: penalty,
      reason: 'Cancelación entre 2 y 12 horas: penalización del 50%',
    );
  }

  if (hoursRemaining < 24) {
    final penalty = tariffAmount * 0.20;
    return CancellationResult(
      canCancel: true,
      penaltyPercentage: 20,
      penaltyAmount: penalty,
      reason: 'Cancelación entre 12 y 24 horas: penalización del 20%',
    );
  }

  return const CancellationResult(
    canCancel: true,
    penaltyPercentage: 0,
    penaltyAmount: 0,
    reason: 'Cancelación libre sin penalización',
  );
}
