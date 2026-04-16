import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/theme/app_theme.dart';
import 'package:medi_citas/core/utils/format_utils.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_bloc.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_event.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_state.dart';

class AppointmentDetailPage extends StatelessWidget {
  final String appointmentId;

  const AppointmentDetailPage({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        Appointment? appointment;
        if (state is HistoryLoaded) {
          try {
            appointment = state.appointments.firstWhere(
              (a) => a.id == appointmentId,
            );
          } catch (_) {
            // Not found
          }
        }

        if (appointment == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle de Cita')),
            body: const Center(child: Text('Cita no encontrada')),
          );
        }

        return _DetailView(appointment: appointment);
      },
    );
  }
}

class _DetailView extends StatelessWidget {
  final Appointment appointment;

  const _DetailView({required this.appointment});

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.statusColor(appointment.status.name);
    final doctor = appointment.doctor;
    final tariff = appointment.tariff;
    final slotEnd = appointment.timeSlot.endTime;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Cita'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status badge
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor),
                ),
                child: Text(
                  appointment.status.displayName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Doctor and appointment info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informacion de la Cita',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Divider(),
                    _DetailRow('Medico', doctor.fullName),
                    _DetailRow('Especialidad', doctor.specialty.displayName),
                    _DetailRow(
                        'Fecha', formatDate(appointment.timeSlot.startTime)),
                    _DetailRow(
                      'Horario',
                      '${formatTime(appointment.timeSlot.startTime)} - ${formatTime(slotEnd)}',
                    ),
                    _DetailRow(
                        'Duracion', '${doctor.specialty.durationMinutes} min'),
                    _DetailRow('Franja', tariff.slotType.shortName),
                    if (appointment.rescheduleCount > 0)
                      _DetailRow('Reprogramaciones',
                          '${appointment.rescheduleCount}/2'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Tariff breakdown
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tarifa',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Divider(),
                    _TariffLine(
                      'Tarifa base',
                      formatCurrency(tariff.baseTariff.toDouble()),
                    ),
                    _TariffLine(
                      'Multiplicador ${tariff.slotType.shortName}',
                      'x${tariff.multiplier}',
                    ),
                    _TariffLine(
                      'Subtotal',
                      formatCurrency(tariff.subtotal),
                    ),
                    if (tariff.followUpApplied)
                      _TariffLine(
                        'Descuento seguimiento',
                        '-${formatCurrency(tariff.discount)}',
                        isDiscount: true,
                      ),
                    const Divider(thickness: 2),
                    _TariffLine(
                      'Total',
                      formatCurrency(tariff.finalAmount),
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // State history timeline
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Historial de Estados',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Divider(),
                    ...appointment.stateHistory.map(
                      (record) => _TimelineEntry(
                        status: record.toStatus,
                        date: record.changedAt,
                        reason: record.reason ?? '',
                        penaltyAmount: record.penaltyAmount,
                        isLast:
                            record == appointment.stateHistory.last,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Action buttons
            if (appointment.canConfirm)
              ElevatedButton.icon(
                onPressed: () {
                  context
                      .read<HistoryBloc>()
                      .add(HistoryAppointmentConfirmed(appointment.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cita confirmada'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  context.pop();
                },
                icon: const Icon(Icons.check_circle),
                label: const Text('Confirmar Cita'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            if (appointment.canCancel) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (appointment.canReschedule)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            context.push('/reschedule/${appointment.id}'),
                        icon: const Icon(Icons.edit_calendar),
                        label: const Text('Reprogramar'),
                      ),
                    ),
                  if (appointment.canReschedule) const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          context.push('/cancel/${appointment.id}'),
                      icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                      label: const Text(
                        'Cancelar',
                        style: TextStyle(color: Colors.red),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (!appointment.canReschedule &&
                appointment.rescheduleCount >= 2 &&
                !appointment.status.isTerminal)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Limite de reprogramaciones alcanzado (2/2)',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.orange,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

class _TariffLine extends StatelessWidget {
  final String label;
  final String amount;
  final bool isTotal;
  final bool isDiscount;

  const _TariffLine(
    this.label,
    this.amount, {
    this.isTotal = false,
    this.isDiscount = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? const TextStyle(fontWeight: FontWeight.bold)
                : null,
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : null,
              color: isTotal
                  ? Theme.of(context).colorScheme.primary
                  : isDiscount
                      ? Colors.green
                      : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  final AppointmentStatus status;
  final DateTime date;
  final String reason;
  final double? penaltyAmount;
  final bool isLast;

  const _TimelineEntry({
    required this.status,
    required this.date,
    required this.reason,
    this.penaltyAmount,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.statusColor(status.name);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: color.withValues(alpha: 0.3),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.displayName,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  Text(
                    formatDateTime(date),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (reason.isNotEmpty)
                    Text(
                      reason,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  if (penaltyAmount != null && penaltyAmount! > 0)
                    Text(
                      'Penalizacion: ${formatCurrency(penaltyAmount!)}',
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
