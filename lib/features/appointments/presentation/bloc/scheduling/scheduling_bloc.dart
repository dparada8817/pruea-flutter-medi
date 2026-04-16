import 'package:bloc/bloc.dart';
import 'package:medi_citas/features/appointments/domain/usecases/calculate_appointment_tariff.dart';
import 'package:medi_citas/features/appointments/domain/usecases/schedule_appointment.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_event.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_state.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';
import 'package:medi_citas/features/doctors/domain/usecases/get_available_slots.dart';

const String _patientId = 'P01';

class SchedulingBloc extends Bloc<SchedulingEvent, SchedulingState> {
  final GetAvailableSlots getAvailableSlots;
  final CalculateAppointmentTariff calculateTariff;
  final ScheduleAppointment scheduleAppointment;

  Doctor? _selectedDoctor;
  DateTime? _selectedSlot;

  SchedulingBloc({
    required this.getAvailableSlots,
    required this.calculateTariff,
    required this.scheduleAppointment,
  }) : super(const SchedulingInitial()) {
    on<SchedulingStarted>(_onStarted);
    on<SchedulingDateSelected>(_onDateSelected);
    on<SchedulingSlotSelected>(_onSlotSelected);
    on<SchedulingConfirmed>(_onConfirmed);
  }

  Future<void> _onStarted(
    SchedulingStarted event,
    Emitter<SchedulingState> emit,
  ) async {
    _selectedDoctor = event.doctor;

    if (event.preselectedSlot != null) {
      add(SchedulingSlotSelected(event.preselectedSlot!));
      return;
    }

    emit(SchedulingDateSelection(doctor: event.doctor));
  }

  Future<void> _onDateSelected(
    SchedulingDateSelected event,
    Emitter<SchedulingState> emit,
  ) async {
    final doctor = _selectedDoctor;
    if (doctor == null) return;

    emit(SchedulingSlotsLoading(doctor: doctor, date: event.date));

    final result = await getAvailableSlots(
      doctor: doctor,
      date: event.date,
    );

    result.fold(
      (failure) => emit(SchedulingError(
        message: failure.message,
        doctor: doctor,
        date: event.date,
      )),
      (slots) => emit(SchedulingSlotsLoaded(
        doctor: doctor,
        date: event.date,
        availableSlots: slots,
      )),
    );
  }

  Future<void> _onSlotSelected(
    SchedulingSlotSelected event,
    Emitter<SchedulingState> emit,
  ) async {
    final doctor = _selectedDoctor;
    if (doctor == null) return;

    _selectedSlot = event.slotStart;

    final tariffResult = await calculateTariff(
      specialty: doctor.specialty,
      appointmentHour: event.slotStart.hour,
      patientId: _patientId,
      doctorId: doctor.id,
    );

    tariffResult.fold(
      (failure) => emit(SchedulingError(
        message: failure.message,
        doctor: doctor,
      )),
      (tariff) => emit(SchedulingConfirmation(
        doctor: doctor,
        slotStart: event.slotStart,
        tariff: tariff,
      )),
    );
  }

  Future<void> _onConfirmed(
    SchedulingConfirmed event,
    Emitter<SchedulingState> emit,
  ) async {
    final doctor = _selectedDoctor;
    final slotStart = _selectedSlot;
    if (doctor == null || slotStart == null) return;

    emit(const SchedulingProcessing());

    final result = await scheduleAppointment(
      patientId: _patientId,
      doctor: doctor,
      slotStart: slotStart,
    );

    result.fold(
      (failure) => emit(SchedulingError(
        message: failure.message,
        doctor: doctor,
      )),
      (appointment) => emit(SchedulingSuccess(appointment: appointment)),
    );
  }
}
