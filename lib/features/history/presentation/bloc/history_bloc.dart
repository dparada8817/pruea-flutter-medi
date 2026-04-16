import 'package:bloc/bloc.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/appointments/domain/usecases/confirm_appointment.dart';
import 'package:medi_citas/features/history/domain/usecases/get_patient_appointments.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_event.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_state.dart';

const String _patientId = 'P01';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final GetPatientAppointments getPatientAppointments;
  final ConfirmAppointment confirmAppointment;

  AppointmentFilter? _currentFilter;

  HistoryBloc({
    required this.getPatientAppointments,
    required this.confirmAppointment,
  }) : super(const HistoryInitial()) {
    on<HistoryLoadRequested>(_onLoadRequested);
    on<HistoryFilterChanged>(_onFilterChanged);
    on<HistoryFilterCleared>(_onFilterCleared);
    on<HistoryAppointmentConfirmed>(_onAppointmentConfirmed);
  }

  Future<void> _onLoadRequested(
    HistoryLoadRequested event,
    Emitter<HistoryState> emit,
  ) async {
    emit(const HistoryLoading());

    final result = await getPatientAppointments(
      patientId: _patientId,
      filter: _currentFilter,
    );

    result.fold(
      (failure) => emit(HistoryError(message: failure.message)),
      (appointments) {
        if (appointments.isEmpty) {
          emit(HistoryEmpty(activeFilter: _currentFilter));
        } else {
          emit(HistoryLoaded(
            appointments: appointments,
            activeFilter: _currentFilter,
          ));
        }
      },
    );
  }

  Future<void> _onFilterChanged(
    HistoryFilterChanged event,
    Emitter<HistoryState> emit,
  ) async {
    _currentFilter = event.filter;
    add(const HistoryLoadRequested());
  }

  Future<void> _onFilterCleared(
    HistoryFilterCleared event,
    Emitter<HistoryState> emit,
  ) async {
    _currentFilter = null;
    add(const HistoryLoadRequested());
  }

  Future<void> _onAppointmentConfirmed(
    HistoryAppointmentConfirmed event,
    Emitter<HistoryState> emit,
  ) async {
    await confirmAppointment(appointmentId: event.appointmentId);
    add(const HistoryLoadRequested());
  }
}
