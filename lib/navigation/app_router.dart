import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/features/appointments/domain/entities/tariff.dart';
import 'package:medi_citas/features/appointments/presentation/pages/appointment_confirmation_page.dart';
import 'package:medi_citas/features/appointments/presentation/pages/cancellation_page.dart';
import 'package:medi_citas/features/appointments/presentation/pages/rescheduling_page.dart';
import 'package:medi_citas/features/appointments/presentation/pages/slot_selection_page.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';
import 'package:medi_citas/features/doctors/presentation/pages/doctor_list_page.dart';
import 'package:medi_citas/features/doctors/presentation/pages/specialty_selection_page.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_bloc.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_event.dart';
import 'package:medi_citas/features/history/presentation/pages/appointment_detail_page.dart';
import 'package:medi_citas/features/history/presentation/pages/appointment_history_page.dart';
import 'package:medi_citas/injection_container.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return _AppShell(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SpecialtySelectionPage(),
          ),
        ),
        GoRoute(
          path: '/history',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: AppointmentHistoryPage(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/doctors',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final specialty = state.extra as Specialty;
        return DoctorListPage(specialty: specialty);
      },
    ),
    GoRoute(
      path: '/schedule/:doctorId',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra;
        if (extra is Doctor) {
          return SlotSelectionPage(doctor: extra);
        }
        if (extra is Map) {
          return SlotSelectionPage(
            doctor: extra['doctor'] as Doctor,
            preselectedSlot: extra['preselectedSlot'] as DateTime?,
          );
        }
        return const Scaffold(
          body: Center(child: Text('Error: Doctor no proporcionado')),
        );
      },
    ),
    GoRoute(
      path: '/schedule/confirm',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return AppointmentConfirmationPage(
          doctor: extra['doctor'] as Doctor,
          slotStart: extra['slotStart'] as DateTime,
          tariff: extra['tariff'] as Tariff,
        );
      },
    ),
    GoRoute(
      path: '/cancel/:appointmentId',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['appointmentId']!;
        return CancellationPage(appointmentId: id);
      },
    ),
    GoRoute(
      path: '/reschedule/:appointmentId',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['appointmentId']!;
        return ReschedulingPage(appointmentId: id);
      },
    ),
    GoRoute(
      path: '/history/:appointmentId',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['appointmentId']!;
        return AppointmentDetailPage(appointmentId: id);
      },
    ),
  ],
);

class _AppShell extends StatefulWidget {
  final Widget child;

  const _AppShell({required this.child});

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
          switch (index) {
            case 0:
              context.go('/');
            case 1:
              context.read<HistoryBloc>().add(const HistoryLoadRequested());
              context.go('/history');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.medical_services_outlined),
            selectedIcon: Icon(Icons.medical_services),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Mis Citas',
          ),
        ],
      ),
    );
  }
}
