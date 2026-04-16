import 'package:dartz/dartz.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/errors/failures.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor.dart';

abstract class DoctorRepository {
  Future<Either<Failure, List<Doctor>>> getDoctorsBySpecialty(
    Specialty specialty,
  );

  Future<Either<Failure, List<Doctor>>> searchDoctorsByName(
    String query, {
    Specialty? specialty,
  });

  Future<Either<Failure, Doctor>> getDoctorById(String doctorId);
}
