import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_citas/core/enums/time_slot_type.dart';
import 'package:medi_citas/core/theme/app_theme.dart';
import 'package:medi_citas/core/utils/date_utils.dart' as app_date_utils;
import 'package:medi_citas/core/utils/format_utils.dart';
import 'package:medi_citas/core/widgets/loading_widget.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/rescheduling/rescheduling_bloc.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/rescheduling/rescheduling_event.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/rescheduling/rescheduling_state.dart';
import 'package:medi_citas/injection_container.dart';

class ReschedulingPage extends StatelessWidget {
  final String appointmentId;

  const ReschedulingPage({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ReschedulingBloc>()
        ..add(ReschedulingStarted(appointmentId: appointmentId)),
      child: const _ReschedulingView(),
    );
  }
}

class _ReschedulingView extends StatelessWidget {
  const _ReschedulingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reprogramar Cita')),
      body: BlocConsumer<ReschedulingBloc, ReschedulingState>(
        listener: (context, state) {
          if (state is ReschedulingSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cita reprogramada exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
            context.go('/history');
          }
          if (state is ReschedulingError) {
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
            ReschedulingInitial() ||
            ReschedulingLoading() =>
              const LoadingWidget(message: 'Cargando...'),
            ReschedulingLimitReached() => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.block, size: 64, color: Colors.orange),
                      const SizedBox(height: 16),
                      const Text(
                        'Esta cita ya ha sido reprogramada 2 veces.\nNo se permite reprogramar nuevamente.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => context.pop(),
                        child: const Text('Volver'),
                      ),
                    ],
                  ),
                ),
              ),
            ReschedulingDateSelection(:final appointment, :final remainingReschedules) =>
              _DateSelectionBody(
                appointment: appointment,
                remainingReschedules: remainingReschedules,
              ),
            ReschedulingSlotsLoaded(:final appointment, :final newDate, :final availableSlots) =>
              _SlotsBody(
                appointmentId: appointment.id,
                doctorName: appointment.doctor.fullName,
                date: newDate,
                slots: availableSlots,
              ),
            ReschedulingConfirmation(
              :final originalAppointment,
              :final newSlotStart,
              :final newTariff,
            ) =>
              _ConfirmationBody(
                originalAppointment: originalAppointment,
                newSlotStart: newSlotStart,
                newTariff: newTariff,
              ),
            ReschedulingProcessing() =>
              const LoadingWidget(message: 'Reprogramando...'),
            ReschedulingSuccess() => const SizedBox.shrink(),
            ReschedulingError() => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}

class _DateSelectionBody extends StatelessWidget {
  final dynamic appointment;
  final int remainingReschedules;

  const _DateSelectionBody({
    required this.appointment,
    required this.remainingReschedules,
  });

  @override
  Widget build(BuildContext context) {
    final businessDays = app_date_utils.getNextBusinessDays(14);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: Colors.blue.shade50,
          child: Text(
            'Reprogramaciones restantes: $remainingReschedules/2',
            style: TextStyle(
              color: Colors.blue.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Selecciona una nueva fecha',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: businessDays.length,
            itemBuilder: (context, index) {
              final day = businessDays[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ActionChip(
                  label: Text(
                    formatDayShort(day),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                  onPressed: () => context
                      .read<ReschedulingBloc>()
                      .add(ReschedulingDateSelected(day)),
                ),
              );
            },
          ),
        ),
        const Expanded(
          child: Center(
            child: Text('Selecciona una fecha para ver los horarios'),
          ),
        ),
      ],
    );
  }
}

class _SlotsBody extends StatelessWidget {
  final String appointmentId;
  final String doctorName;
  final DateTime date;
  final List<DateTime> slots;

  const _SlotsBody({
    required this.appointmentId,
    required this.doctorName,
    required this.date,
    required this.slots,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '${formatDateLong(date)} - $doctorName',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: slots.isEmpty
              ? const Center(
                  child: Text('No hay horarios disponibles para esta fecha'),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.2,
                  ),
                  itemCount: slots.length,
                  itemBuilder: (context, index) {
                    final slot = slots[index];
                    final type = TimeSlotType.fromHour(slot.hour);
                    final color = AppTheme.slotTypeColor(type.name);
                    return Material(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: () => context
                            .read<ReschedulingBloc>()
                            .add(ReschedulingSlotSelected(slot)),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: color),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            formatTime(slot),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ConfirmationBody extends StatelessWidget {
  final dynamic originalAppointment;
  final DateTime newSlotStart;
  final dynamic newTariff;

  const _ConfirmationBody({
    required this.originalAppointment,
    required this.newSlotStart,
    required this.newTariff,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
                    'Cambio de Horario',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Horario actual',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.outline,
                                  ),
                            ),
                            Text(
                              formatDateTime(
                                originalAppointment.timeSlot.startTime,
                              ),
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Nuevo horario',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.outline,
                                  ),
                            ),
                            Text(
                              formatDateTime(newSlotStart),
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                    'Nueva Tarifa',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total'),
                      Text(
                        formatCurrency(newTariff.finalAmount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context
                .read<ReschedulingBloc>()
                .add(const ReschedulingConfirmed()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Confirmar Reprogramacion',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
