import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_citas/core/utils/format_utils.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_bloc.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_event.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_state.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';
import 'package:medi_citas/injection_container.dart';

class AppointmentConfirmationPage extends StatelessWidget {
  final Doctor doctor;
  final DateTime slotStart;
  final Tariff tariff;

  const AppointmentConfirmationPage({
    super.key,
    required this.doctor,
    required this.slotStart,
    required this.tariff,
  });

  @override
  Widget build(BuildContext context) {
    final slotEnd = slotStart.add(
      Duration(minutes: doctor.specialty.durationMinutes),
    );

    return BlocProvider(
      create: (_) => sl<SchedulingBloc>()
        ..add(SchedulingStarted(doctor: doctor, preselectedSlot: slotStart)),
      child: BlocListener<SchedulingBloc, SchedulingState>(
        listener: (context, state) {
          if (state is SchedulingSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cita agendada exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
            context.go('/history');
          }
          if (state is SchedulingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Confirmar Cita'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Resumen de la Cita',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Divider(),
                        _InfoRow(
                          icon: Icons.person,
                          label: 'Medico',
                          value: doctor.fullName,
                        ),
                        _InfoRow(
                          icon: Icons.medical_services,
                          label: 'Especialidad',
                          value: doctor.specialty.displayName,
                        ),
                        _InfoRow(
                          icon: Icons.calendar_today,
                          label: 'Fecha',
                          value: formatDateLong(slotStart),
                        ),
                        _InfoRow(
                          icon: Icons.schedule,
                          label: 'Hora',
                          value:
                              '${formatTime(slotStart)} - ${formatTime(slotEnd)}',
                        ),
                        _InfoRow(
                          icon: Icons.timer,
                          label: 'Duracion',
                          value:
                              '${doctor.specialty.durationMinutes} minutos',
                        ),
                        _InfoRow(
                          icon: Icons.access_time,
                          label: 'Franja',
                          value:
                              '${tariff.slotType.shortName} (x${tariff.multiplier})',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Desglose de Tarifa',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Divider(),
                        _TariffRow(
                          label:
                              'Tarifa base (${doctor.specialty.displayName})',
                          amount: tariff.baseTariff.toDouble(),
                        ),
                        _TariffRow(
                          label:
                              'Multiplicador ${tariff.slotType.shortName} (x${tariff.multiplier})',
                          amount: tariff.subtotal,
                          isSubtotal: true,
                        ),
                        if (tariff.followUpApplied)
                          _TariffRow(
                            label: 'Descuento seguimiento (-15%)',
                            amount: -tariff.discount,
                            isDiscount: true,
                          ),
                        const Divider(thickness: 2),
                        _TariffRow(
                          label: 'Total',
                          amount: tariff.finalAmount,
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),
                ),
                if (tariff.followUpApplied) ...[
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.green.shade50,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.green),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Se aplica descuento de seguimiento por tener una cita completada con este medico en los ultimos 30 dias.',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                BlocBuilder<SchedulingBloc, SchedulingState>(
                  builder: (context, state) {
                    final isProcessing = state is SchedulingProcessing;
                    return ElevatedButton(
                      onPressed: isProcessing
                          ? null
                          : () => context
                              .read<SchedulingBloc>()
                              .add(const SchedulingConfirmed()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.primary,
                        foregroundColor:
                            Theme.of(context).colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Confirmar Cita',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TariffRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;
  final bool isSubtotal;
  final bool isDiscount;

  const _TariffRow({
    required this.label,
    required this.amount,
    this.isTotal = false,
    this.isSubtotal = false,
    this.isDiscount = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: isTotal
                  ? Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      )
                  : Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            formatCurrency(amount.abs()),
            style: isTotal
                ? Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    )
                : isDiscount
                    ? Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.green,
                        )
                    : Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
