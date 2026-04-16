import 'package:mocktail/mocktail.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/appointments/domain/usecases/calculate_appointment_tariff.dart';
import 'package:medi_citas/features/appointments/domain/usecases/cancel_appointment.dart';
import 'package:medi_citas/features/appointments/domain/usecases/confirm_appointment.dart';
import 'package:medi_citas/features/appointments/domain/usecases/reschedule_appointment.dart';
import 'package:medi_citas/features/appointments/domain/usecases/schedule_appointment.dart';
import 'package:medi_citas/features/doctors/domain/repositories/doctor_repository.dart';
import 'package:medi_citas/features/doctors/domain/usecases/get_available_slots.dart';
import 'package:medi_citas/features/doctors/domain/usecases/get_doctors_by_specialty.dart';
import 'package:medi_citas/features/doctors/domain/usecases/search_doctors.dart';
import 'package:medi_citas/features/history/domain/usecases/get_patient_appointments.dart';

class MockDoctorRepository extends Mock implements DoctorRepository {}

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

class MockGetDoctorsBySpecialty extends Mock implements GetDoctorsBySpecialty {}

class MockSearchDoctors extends Mock implements SearchDoctors {}

class MockGetAvailableSlots extends Mock implements GetAvailableSlots {}

class MockScheduleAppointment extends Mock implements ScheduleAppointment {}

class MockCancelAppointment extends Mock implements CancelAppointment {}

class MockRescheduleAppointment extends Mock implements RescheduleAppointment {}

class MockConfirmAppointment extends Mock implements ConfirmAppointment {}

class MockCalculateAppointmentTariff extends Mock
    implements CalculateAppointmentTariff {}

class MockGetPatientAppointments extends Mock
    implements GetPatientAppointments {}
