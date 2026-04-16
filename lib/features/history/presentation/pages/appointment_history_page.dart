import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_citas/core/enums/appointment_status.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/theme/app_theme.dart';
import 'package:medi_citas/core/utils/format_utils.dart';
import 'package:medi_citas/core/widgets/empty_state_widget.dart';
import 'package:medi_citas/core/widgets/error_widget.dart';
import 'package:medi_citas/core/widgets/loading_widget.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_bloc.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_event.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_state.dart';

class AppointmentHistoryPage extends StatelessWidget {
  const AppointmentHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Citas'),
      ),
      body: Column(
        children: [
          const _FilterBar(),
          Expanded(
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, state) {
                return switch (state) {
                  HistoryInitial() => const SizedBox.shrink(),
                  HistoryLoading() =>
                    const LoadingWidget(message: 'Cargando citas...'),
                  HistoryEmpty() => const EmptyStateWidget(
                      message: 'No tienes citas registradas',
                      icon: Icons.calendar_month_outlined,
                    ),
                  HistoryError(:final message) => AppErrorWidget(
                      message: message,
                      onRetry: () => context
                          .read<HistoryBloc>()
                          .add(const HistoryLoadRequested()),
                    ),
                  HistoryLoaded(:final appointments) =>
                    RefreshIndicator(
                      onRefresh: () async {
                        context
                            .read<HistoryBloc>()
                            .add(const HistoryLoadRequested());
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: appointments.length,
                        itemBuilder: (context, index) {
                          return _AppointmentTile(
                            appointment: appointments[index],
                          );
                        },
                      ),
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatefulWidget {
  const _FilterBar();

  @override
  State<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<_FilterBar> {
  AppointmentStatus? _selectedStatus;
  Specialty? _selectedSpecialty;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Todos'),
                  selected: _selectedStatus == null && _selectedSpecialty == null,
                  onSelected: (_) {
                    setState(() {
                      _selectedStatus = null;
                      _selectedSpecialty = null;
                    });
                    context
                        .read<HistoryBloc>()
                        .add(const HistoryFilterCleared());
                  },
                ),
                const SizedBox(width: 8),
                ...AppointmentStatus.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status.displayName),
                      selected: _selectedStatus == status,
                      backgroundColor: AppTheme.statusColor(status.name)
                          .withValues(alpha: 0.1),
                      selectedColor: AppTheme.statusColor(status.name)
                          .withValues(alpha: 0.3),
                      onSelected: (selected) {
                        setState(() {
                          _selectedStatus = selected ? status : null;
                        });
                        _applyFilters();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: Specialty.values
                  .map(
                    (specialty) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(specialty.displayName),
                        selected: _selectedSpecialty == specialty,
                        onSelected: (selected) {
                          setState(() {
                            _selectedSpecialty =
                                selected ? specialty : null;
                          });
                          _applyFilters();
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  void _applyFilters() {
    context.read<HistoryBloc>().add(
          HistoryFilterChanged(
            AppointmentFilter(
              status: _selectedStatus,
              specialty: _selectedSpecialty,
            ),
          ),
        );
  }
}

class _AppointmentTile extends StatelessWidget {
  final Appointment appointment;

  const _AppointmentTile({required this.appointment});

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.statusColor(appointment.status.name);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/history/${appointment.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 64,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.doctor.fullName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      appointment.doctor.specialty.displayName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDateTime(appointment.timeSlot.startTime),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      appointment.status.displayName,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatCurrency(appointment.tariff.finalAmount),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
