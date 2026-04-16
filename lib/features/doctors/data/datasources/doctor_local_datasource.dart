import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';

class DoctorLocalDatasource {
  final List<Doctor> _doctors = const [
    Doctor(
      id: 'M01',
      fullName: 'Dra. Ana López',
      specialty: Specialty.cardiologia,
      rating: 4.8,
      maxAppointmentsPerDay: 12,
    ),
    Doctor(
      id: 'M02',
      fullName: 'Dr. Carlos Ruiz',
      specialty: Specialty.medicinaGeneral,
      rating: 4.5,
      maxAppointmentsPerDay: 16,
    ),
    Doctor(
      id: 'M03',
      fullName: 'Dra. María Torres',
      specialty: Specialty.dermatologia,
      rating: 4.9,
      maxAppointmentsPerDay: 14,
    ),
    Doctor(
      id: 'M04',
      fullName: 'Dr. Jorge Patel',
      specialty: Specialty.pediatria,
      rating: 4.7,
      maxAppointmentsPerDay: 16,
    ),
    Doctor(
      id: 'M05',
      fullName: 'Dra. Laura Sánchez',
      specialty: Specialty.ortopedia,
      rating: 4.6,
      maxAppointmentsPerDay: 10,
    ),
    Doctor(
      id: 'M06',
      fullName: 'Dr. Andrés Moreno',
      specialty: Specialty.neurologia,
      rating: 4.8,
      maxAppointmentsPerDay: 8,
    ),
    Doctor(
      id: 'M07',
      fullName: 'Dra. Sofía Herrera',
      specialty: Specialty.oftalmologia,
      rating: 4.4,
      maxAppointmentsPerDay: 14,
    ),
    Doctor(
      id: 'M08',
      fullName: 'Dra. Camila Díaz',
      specialty: Specialty.ginecologia,
      rating: 4.7,
      maxAppointmentsPerDay: 12,
    ),
  ];

  List<Doctor> getAllDoctors() => _doctors;

  List<Doctor> getDoctorsBySpecialty(Specialty specialty) {
    return _doctors.where((d) => d.specialty == specialty).toList();
  }

  List<Doctor> searchByName(String query, {Specialty? specialty}) {
    final lowerQuery = query.toLowerCase();
    return _doctors.where((d) {
      final matchesName = d.fullName.toLowerCase().contains(lowerQuery);
      final matchesSpecialty =
          specialty == null || d.specialty == specialty;
      return matchesName && matchesSpecialty;
    }).toList();
  }

  Doctor? getDoctorById(String id) {
    try {
      return _doctors.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }
}
