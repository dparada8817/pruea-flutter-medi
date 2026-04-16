import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/doctors/data/datasources/doctor_local_datasource.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';
import 'package:medi_citas/features/doctors/domain/repositories/doctor_repository.dart';

class DoctorRepositoryImpl implements DoctorRepository {
  final DoctorLocalDatasource datasource;

  const DoctorRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, List<Doctor>>> getDoctorsBySpecialty(
    Specialty specialty,
  ) async {
    return Right(datasource.getDoctorsBySpecialty(specialty));
  }

  @override
  Future<Either<Failure, List<Doctor>>> searchDoctorsByName(
    String query, {
    Specialty? specialty,
  }) async {
    return Right(datasource.searchByName(query, specialty: specialty));
  }

  @override
  Future<Either<Failure, Doctor>> getDoctorById(String doctorId) async {
    final doctor = datasource.getDoctorById(doctorId);
    if (doctor == null) {
      return const Left(NotFoundFailure('Médico no encontrado'));
    }
    return Right(doctor);
  }
}
