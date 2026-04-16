import 'package:get_it/get_it.dart';
import 'package:medi_citas/features/appointments/data/datasources/appointment_local_datasource.dart';
import 'package:medi_citas/features/appointments/data/repositories/appointment_repository_impl.dart';
import 'package:medi_citas/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:medi_citas/features/appointments/domain/usecases/calculate_appointment_tariff.dart';
import 'package:medi_citas/features/appointments/domain/usecases/cancel_appointment.dart';
import 'package:medi_citas/features/appointments/domain/usecases/confirm_appointment.dart';
import 'package:medi_citas/features/appointments/domain/usecases/reschedule_appointment.dart';
import 'package:medi_citas/features/appointments/domain/usecases/schedule_appointment.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/cancellation/cancellation_bloc.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/rescheduling/rescheduling_bloc.dart';
import 'package:medi_citas/features/appointments/presentation/bloc/scheduling/scheduling_bloc.dart';
import 'package:medi_citas/features/doctors/data/datasources/doctor_local_datasource.dart';
import 'package:medi_citas/features/doctors/data/repositories/doctor_repository_impl.dart';
import 'package:medi_citas/features/doctors/domain/repositories/doctor_repository.dart';
import 'package:medi_citas/features/doctors/domain/usecases/get_available_slots.dart';
import 'package:medi_citas/features/doctors/domain/usecases/get_doctors_by_specialty.dart';
import 'package:medi_citas/features/doctors/domain/usecases/search_doctors.dart';
import 'package:medi_citas/features/doctors/presentation/bloc/doctor_list_bloc.dart';
import 'package:medi_citas/features/history/domain/usecases/get_patient_appointments.dart';
import 'package:medi_citas/features/history/presentation/bloc/history_bloc.dart';

final sl = GetIt.instance;

void initDependencies() {
  // Data Sources
  sl.registerLazySingleton(() => DoctorLocalDatasource());
  sl.registerLazySingleton(
    () => AppointmentLocalDatasource(doctorDatasource: sl()),
  );

  // Repositories
  sl.registerLazySingleton<DoctorRepository>(
    () => DoctorRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton<AppointmentRepository>(
    () => AppointmentRepositoryImpl(datasource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(
    () => GetDoctorsBySpecialty(
      doctorRepository: sl(),
      appointmentRepository: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => SearchDoctors(
      doctorRepository: sl(),
      appointmentRepository: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => GetAvailableSlots(appointmentRepository: sl()),
  );
  sl.registerLazySingleton(
    () => ScheduleAppointment(appointmentRepository: sl()),
  );
  sl.registerLazySingleton(
    () => CancelAppointment(appointmentRepository: sl()),
  );
  sl.registerLazySingleton(
    () => RescheduleAppointment(appointmentRepository: sl()),
  );
  sl.registerLazySingleton(
    () => ConfirmAppointment(appointmentRepository: sl()),
  );
  sl.registerLazySingleton(
    () => CalculateAppointmentTariff(appointmentRepository: sl()),
  );
  sl.registerLazySingleton(
    () => GetPatientAppointments(appointmentRepository: sl()),
  );

  // BLoCs
  sl.registerFactory(
    () => DoctorListBloc(
      getDoctorsBySpecialty: sl(),
      searchDoctors: sl(),
    ),
  );
  sl.registerFactory(
    () => SchedulingBloc(
      getAvailableSlots: sl(),
      calculateTariff: sl(),
      scheduleAppointment: sl(),
    ),
  );
  sl.registerFactory(
    () => CancellationBloc(
      cancelAppointment: sl(),
      appointmentRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => ReschedulingBloc(
      rescheduleAppointment: sl(),
      getAvailableSlots: sl(),
      calculateTariff: sl(),
      appointmentRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => HistoryBloc(
      getPatientAppointments: sl(),
      confirmAppointment: sl(),
    ),
  );
}
