import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_citas/core/enums/time_slot_type.dart';
import 'package:medi_citas/core/theme/app_theme.dart';
import 'package:medi_citas/core/utils/date_utils.dart' as app_date_utils;
import 'package:medi_citas/core/utils/format_utils.dart';
import 'package:medi_citas/core/widgets/empty_state_widget.dart';
import 'package:medi_citas/core/widgets/loading_widget.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_bloc.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_event.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_state.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';
import 'package:medi_citas/injection_container.dart';

class SlotSelectionPage extends StatelessWidget {
  final Doctor doctor;
  final DateTime? preselectedSlot;

  const SlotSelectionPage({
    super.key,
    required this.doctor,
    this.preselectedSlot,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SchedulingBloc>()
        ..add(SchedulingStarted(
          doctor: doctor,
          preselectedSlot: preselectedSlot,
        )),
      child: _SlotSelectionView(doctor: doctor),
    );
  }
}

class _SlotSelectionView extends StatelessWidget {
  final Doctor doctor;

  const _SlotSelectionView({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SchedulingBloc, SchedulingState>(
      listener: (context, state) {
        if (state is SchedulingConfirmation) {
          context.push('/schedule/confirm', extra: {
            'doctor': state.doctor,
            'slotStart': state.slotStart,
            'tariff': state.tariff,
          });
        }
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
          title: Text('Agendar con ${doctor.fullName}'),
        ),
        body: BlocBuilder<SchedulingBloc, SchedulingState>(
          builder: (context, state) {
            return switch (state) {
              SchedulingInitial() => const SizedBox.shrink(),
              SchedulingDateSelection() => _DateSelectionBody(doctor: doctor),
              SchedulingSlotsLoading() =>
                const LoadingWidget(message: 'Cargando horarios...'),
              SchedulingSlotsLoaded(:final availableSlots, :final date) =>
                _SlotsBody(
                  doctor: doctor,
                  date: date,
                  slots: availableSlots,
                ),
              SchedulingProcessing() =>
                const LoadingWidget(message: 'Agendando cita...'),
              SchedulingConfirmation() => const SizedBox.shrink(),
              SchedulingSuccess() => const SizedBox.shrink(),
              SchedulingError(:final doctor, :final date) => _DateSelectionBody(
                  doctor: doctor ?? this.doctor,
                ),
            };
          },
        ),
      ),
    );
  }
}

class _DateSelectionBody extends StatelessWidget {
  final Doctor doctor;

  const _DateSelectionBody({required this.doctor});

  @override
  Widget build(BuildContext context) {
    final businessDays = app_date_utils.getNextBusinessDays(14);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DoctorHeader(doctor: doctor),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Selecciona una fecha',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: businessDays.length,
            itemBuilder: (context, index) {
              final day = businessDays[index];
              final isSaturday = day.weekday == DateTime.saturday;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ActionChip(
                  label: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatDayShort(day),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSaturday ? Colors.orange.shade700 : null,
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: isSaturday
                      ? Colors.orange.shade50
                      : null,
                  onPressed: () => context
                      .read<SchedulingBloc>()
                      .add(SchedulingDateSelected(day)),
                ),
              );
            },
          ),
        ),
        const Expanded(
          child: Center(
            child: Text('Selecciona una fecha para ver los horarios disponibles'),
          ),
        ),
      ],
    );
  }
}

class _SlotsBody extends StatelessWidget {
  final Doctor doctor;
  final DateTime date;
  final List<DateTime> slots;

  const _SlotsBody({
    required this.doctor,
    required this.date,
    required this.slots,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DoctorHeader(doctor: doctor),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                formatDateLong(date),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context
                    .read<SchedulingBloc>()
                    .add(SchedulingStarted(doctor: doctor)),
                child: const Text('Cambiar fecha'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Legend
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _LegendItem(color: AppTheme.slotTypeColor('temprana'), label: 'Temprana'),
              const SizedBox(width: 12),
              _LegendItem(color: AppTheme.slotTypeColor('regular'), label: 'Regular'),
              const SizedBox(width: 12),
              _LegendItem(color: AppTheme.slotTypeColor('premium'), label: 'Premium'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: slots.isEmpty
              ? const EmptyStateWidget(
                  message: 'No hay horarios disponibles para esta fecha',
                  icon: Icons.schedule,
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
                    return _SlotChip(
                      time: formatTime(slot),
                      color: AppTheme.slotTypeColor(type.name),
                      onTap: () => context
                          .read<SchedulingBloc>()
                          .add(SchedulingSlotSelected(slot)),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _DoctorHeader extends StatelessWidget {
  final Doctor doctor;

  const _DoctorHeader({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              doctor.fullName.substring(0, 2).toUpperCase(),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                doctor.fullName,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                '${doctor.specialty.displayName} - ${doctor.specialty.durationMinutes} min',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  final String time;
  final Color color;
  final VoidCallback onTap;

  const _SlotChip({
    required this.time,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            time,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color.withValues(alpha: 1.0),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
