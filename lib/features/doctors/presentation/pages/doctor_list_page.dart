import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/widgets/empty_state_widget.dart';
import 'package:medi_citas/core/widgets/error_widget.dart';
import 'package:medi_citas/core/widgets/loading_widget.dart';
import 'package:medi_citas/features/doctors/presentation/bloc/doctor_list_bloc.dart';
import 'package:medi_citas/features/doctors/presentation/bloc/doctor_list_event.dart';
import 'package:medi_citas/features/doctors/presentation/bloc/doctor_list_state.dart';
import 'package:medi_citas/features/doctors/presentation/widgets/doctor_card.dart';
import 'package:medi_citas/injection_container.dart';

class DoctorListPage extends StatelessWidget {
  final Specialty specialty;

  const DoctorListPage({super.key, required this.specialty});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<DoctorListBloc>()..add(SpecialtySelected(specialty)),
      child: _DoctorListView(specialty: specialty),
    );
  }
}

class _DoctorListView extends StatelessWidget {
  final Specialty specialty;

  const _DoctorListView({required this.specialty});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(specialty.displayName),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearch(context),
          ),
        ],
      ),
      body: BlocBuilder<DoctorListBloc, DoctorListState>(
        builder: (context, state) {
          return switch (state) {
            DoctorListInitial() => const SizedBox.shrink(),
            DoctorListLoading() =>
              const LoadingWidget(message: 'Buscando medicos...'),
            DoctorListEmpty() => const EmptyStateWidget(
                message: 'No hay medicos disponibles para esta especialidad',
                icon: Icons.person_off,
              ),
            DoctorListError(:final message) => AppErrorWidget(
                message: message,
                onRetry: () => context
                    .read<DoctorListBloc>()
                    .add(SpecialtySelected(specialty)),
              ),
            DoctorListLoaded(:final doctors) => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: doctors.length,
                itemBuilder: (context, index) {
                  final availability = doctors[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DoctorCard(
                      doctorAvailability: availability,
                      onTap: () => context.push(
                        '/schedule/${availability.doctor.id}',
                        extra: availability.doctor,
                      ),
                      onSlotTap: (slot) => context.push(
                        '/schedule/${availability.doctor.id}',
                        extra: {
                          'doctor': availability.doctor,
                          'preselectedSlot': slot,
                        },
                      ),
                    ),
                  );
                },
              ),
          };
        },
      ),
    );
  }

  void _showSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: _DoctorSearchDelegate(
        bloc: context.read<DoctorListBloc>(),
      ),
    );
  }
}

class _DoctorSearchDelegate extends SearchDelegate<String> {
  final DoctorListBloc bloc;

  _DoctorSearchDelegate({required this.bloc});

  @override
  String get searchFieldLabel => 'Buscar medico...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
          bloc.add(const DoctorSearchQueryChanged(''));
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        bloc.add(const DoctorSearchQueryChanged(''));
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    bloc.add(DoctorSearchQueryChanged(query));
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.length >= 2) {
      bloc.add(DoctorSearchQueryChanged(query));
    }
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    return BlocBuilder<DoctorListBloc, DoctorListState>(
      bloc: bloc,
      builder: (context, state) {
        return switch (state) {
          DoctorListLoading() =>
            const LoadingWidget(message: 'Buscando...'),
          DoctorListLoaded(:final doctors) => ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: doctors.length,
              itemBuilder: (context, index) {
                final availability = doctors[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DoctorCard(
                    doctorAvailability: availability,
                    onTap: () {
                      close(context, '');
                      context.push(
                        '/schedule/${availability.doctor.id}',
                        extra: availability.doctor,
                      );
                    },
                    onSlotTap: (slot) {
                      close(context, '');
                      context.push(
                        '/schedule/${availability.doctor.id}',
                        extra: {
                          'doctor': availability.doctor,
                          'preselectedSlot': slot,
                        },
                      );
                    },
                  ),
                );
              },
            ),
          DoctorListEmpty() => const EmptyStateWidget(
              message: 'No se encontraron medicos',
              icon: Icons.person_search,
            ),
          _ => const Center(
              child: Text('Escribe al menos 2 caracteres para buscar'),
            ),
        };
      },
    );
  }
}
