import 'package:bloc/bloc.dart';
import 'package:medi_citas/core/utils/cancellation_calculator.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/appointments/domain/usecases/cancel_appointment.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/cancellation/cancellation_event.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/cancellation/cancellation_state.dart';

class CancellationBloc extends Bloc<CancellationEvent, CancellationState> {
  final CancelAppointment cancelAppointment;
  final AppointmentRepository appointmentRepository;

  String? _appointmentId;

  CancellationBloc({
    required this.cancelAppointment,
    required this.appointmentRepository,
  }) : super(const CancellationInitial()) {
    on<CancellationRequested>(_onRequested);
    on<CancellationConfirmed>(_onConfirmed);
  }

  Future<void> _onRequested(
    CancellationRequested event,
    Emitter<CancellationState> emit,
  ) async {
    _appointmentId = event.appointmentId;
    emit(const CancellationLoading());

    final result =
        await appointmentRepository.getAppointmentById(event.appointmentId);

    result.fold(
      (failure) => emit(CancellationError(message: failure.message)),
      (appointment) {
        final now = DateTime.now();
        final cancellation = calculateCancellationPenalty(
          appointmentTime: appointment.timeSlot.startTime,
          currentTime: now,
          tariffAmount: appointment.tariff.finalAmount,
        );

        emit(CancellationPreview(
          appointment: appointment,
          penaltyAmount: cancellation.penaltyAmount,
          penaltyPercentage: cancellation.penaltyPercentage,
          canCancel: cancellation.canCancel,
          reason: cancellation.reason,
        ));
      },
    );
  }

  Future<void> _onConfirmed(
    CancellationConfirmed event,
    Emitter<CancellationState> emit,
  ) async {
    if (_appointmentId == null) return;

    emit(const CancellationProcessing());

    final result = await cancelAppointment(appointmentId: _appointmentId!);

    result.fold(
      (failure) => emit(CancellationError(message: failure.message)),
      (appointment) {
        final lastChange = appointment.stateHistory.last;
        emit(CancellationSuccess(
          penaltyCharged: lastChange.penaltyAmount ?? 0,
        ));
      },
    );
  }
}
