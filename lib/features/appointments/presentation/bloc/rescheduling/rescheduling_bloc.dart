import 'package:bloc/bloc.dart';
import 'package:medi_citas/features/appointments/domain/entities/appointment.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/appointments/domain/usecases/calculate_appointment_tariff.dart';
import 'package:medi_citas/features/appointments/domain/usecases/reschedule_appointment.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/rescheduling/rescheduling_event.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/rescheduling/rescheduling_state.dart';
import 'package:medi_citas/features/doctors/domain/usecases/get_available_slots.dart';

class ReschedulingBloc extends Bloc<ReschedulingEvent, ReschedulingState> {
  final RescheduleAppointment rescheduleAppointment;
  final GetAvailableSlots getAvailableSlots;
  final CalculateAppointmentTariff calculateTariff;
  final AppointmentRepository appointmentRepository;

  Appointment? _appointment;
  DateTime? _newSlotStart;

  ReschedulingBloc({
    required this.rescheduleAppointment,
    required this.getAvailableSlots,
    required this.calculateTariff,
    required this.appointmentRepository,
  }) : super(const ReschedulingInitial()) {
    on<ReschedulingStarted>(_onStarted);
    on<ReschedulingDateSelected>(_onDateSelected);
    on<ReschedulingSlotSelected>(_onSlotSelected);
    on<ReschedulingConfirmed>(_onConfirmed);
  }

  Future<void> _onStarted(
    ReschedulingStarted event,
    Emitter<ReschedulingState> emit,
  ) async {
    emit(const ReschedulingLoading());

    final result =
        await appointmentRepository.getAppointmentById(event.appointmentId);

    result.fold(
      (failure) => emit(ReschedulingError(message: failure.message)),
      (appointment) {
        _appointment = appointment;

        if (appointment.rescheduleCount >= 2) {
          emit(const ReschedulingLimitReached());
          return;
        }

        emit(ReschedulingDateSelection(
          appointment: appointment,
          remainingReschedules: 2 - appointment.rescheduleCount,
        ));
      },
    );
  }

  Future<void> _onDateSelected(
    ReschedulingDateSelected event,
    Emitter<ReschedulingState> emit,
  ) async {
    final appointment = _appointment;
    if (appointment == null) return;

    emit(const ReschedulingLoading());

    final result = await getAvailableSlots(
      doctor: appointment.doctor,
      date: event.newDate,
      excludeAppointmentId: appointment.id,
    );

    result.fold(
      (failure) => emit(ReschedulingError(message: failure.message)),
      (slots) => emit(ReschedulingSlotsLoaded(
        appointment: appointment,
        newDate: event.newDate,
        availableSlots: slots,
      )),
    );
  }

  Future<void> _onSlotSelected(
    ReschedulingSlotSelected event,
    Emitter<ReschedulingState> emit,
  ) async {
    final appointment = _appointment;
    if (appointment == null) return;

    _newSlotStart = event.newSlotStart;

    final tariffResult = await calculateTariff(
      specialty: appointment.doctor.specialty,
      appointmentHour: event.newSlotStart.hour,
      patientId: appointment.patientId,
      doctorId: appointment.doctor.id,
    );

    tariffResult.fold(
      (failure) => emit(ReschedulingError(message: failure.message)),
      (tariff) => emit(ReschedulingConfirmation(
        originalAppointment: appointment,
        newSlotStart: event.newSlotStart,
        newTariff: tariff,
      )),
    );
  }

  Future<void> _onConfirmed(
    ReschedulingConfirmed event,
    Emitter<ReschedulingState> emit,
  ) async {
    final appointment = _appointment;
    final newSlotStart = _newSlotStart;
    if (appointment == null || newSlotStart == null) return;

    emit(const ReschedulingProcessing());

    final result = await rescheduleAppointment(
      appointmentId: appointment.id,
      newSlotStart: newSlotStart,
    );

    result.fold(
      (failure) => emit(ReschedulingError(message: failure.message)),
      (updated) => emit(ReschedulingSuccess(updatedAppointment: updated)),
    );
  }
}
