import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_citas/core/utils/format_utils.dart';
import 'package:medi_citas/core/widgets/loading_widget.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/cancellation/cancellation_bloc.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/cancellation/cancellation_event.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/cancellation/cancellation_state.dart';
import 'package:medi_citas/injection_container.dart';

class CancellationPage extends StatelessWidget {
  final String appointmentId;

  const CancellationPage({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CancellationBloc>()
        ..add(CancellationRequested(appointmentId: appointmentId)),
      child: const _CancellationView(),
    );
  }
}

class _CancellationView extends StatelessWidget {
  const _CancellationView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cancelar Cita')),
      body: BlocConsumer<CancellationBloc, CancellationState>(
        listener: (context, state) {
          if (state is CancellationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.penaltyCharged > 0
                    ? 'Cita cancelada. Penalizacion: ${formatCurrency(state.penaltyCharged)}'
                    : 'Cita cancelada sin penalizacion'),
                backgroundColor: Colors.orange,
              ),
            );
            context.go('/history');
          }
          if (state is CancellationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return switch (state) {
            CancellationInitial() ||
            CancellationLoading() =>
              const LoadingWidget(message: 'Cargando informacion...'),
            CancellationPreview(
              :final appointment,
              :final penaltyAmount,
              :final penaltyPercentage,
              :final canCancel,
              :final reason,
            ) =>
              SingleChildScrollView(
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
                              'Informacion de la Cita',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Divider(),
                            Text('Medico: ${appointment.doctor.fullName}'),
                            const SizedBox(height: 4),
                            Text(
                                'Especialidad: ${appointment.doctor.specialty.displayName}'),
                            const SizedBox(height: 4),
                            Text(
                                'Fecha: ${formatDateTime(appointment.timeSlot.startTime)}'),
                            const SizedBox(height: 4),
                            Text(
                                'Tarifa: ${formatCurrency(appointment.tariff.finalAmount)}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      color: canCancel
                          ? (penaltyAmount > 0
                              ? Colors.orange.shade50
                              : Colors.green.shade50)
                          : Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  canCancel
                                      ? Icons.info_outline
                                      : Icons.block,
                                  color: canCancel
                                      ? (penaltyAmount > 0
                                          ? Colors.orange
                                          : Colors.green)
                                      : Colors.red,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Penalizacion',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(reason),
                            if (canCancel && penaltyAmount > 0) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Monto: ${formatCurrency(penaltyAmount)} (${penaltyPercentage.toInt()}%)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (canCancel)
                      ElevatedButton(
                        onPressed: () => _showConfirmDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Confirmar Cancelacion',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      const Card(
                        color: Color(0xFFFFF3E0),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(Icons.warning_amber, color: Colors.orange),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'No es posible cancelar esta cita debido a la proximidad del horario.',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            CancellationProcessing() =>
              const LoadingWidget(message: 'Cancelando cita...'),
            CancellationSuccess() => const SizedBox.shrink(),
            CancellationError(:final message) => Center(
                child: Text(message),
              ),
          };
        },
      ),
    );
  }

  void _showConfirmDialog(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar Cancelacion'),
        content: const Text(
          'Esta seguro de que desea cancelar esta cita? Esta accion no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('No, volver'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context
                  .read<CancellationBloc>()
                  .add(const CancellationConfirmed());
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Si, cancelar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
