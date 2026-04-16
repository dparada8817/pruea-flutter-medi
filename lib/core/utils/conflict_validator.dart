const int bufferMinutes = 10;

class SlotInfo {
  final DateTime start;
  final DateTime end;

  const SlotInfo({required this.start, required this.end});
}

bool hasPatientConflict({
  required DateTime proposedStart,
  required DateTime proposedEnd,
  required List<SlotInfo> patientAppointments,
}) {
  for (final existing in patientAppointments) {
    if (proposedStart.isBefore(existing.end) &&
        proposedEnd.isAfter(existing.start)) {
      return true;
    }
  }
  return false;
}

bool hasDoctorConflict({
  required DateTime proposedStart,
  required DateTime proposedEnd,
  required List<SlotInfo> doctorAppointments,
}) {
  for (final existing in doctorAppointments) {
    final existingEndWithBuffer =
        existing.end.add(const Duration(minutes: bufferMinutes));
    final proposedEndWithBuffer =
        proposedEnd.add(const Duration(minutes: bufferMinutes));

    if (proposedStart.isBefore(existingEndWithBuffer) &&
        proposedEndWithBuffer.isAfter(existing.start)) {
      return true;
    }
  }
  return false;
}

bool hasScheduleConflict({
  required DateTime proposedStart,
  required DateTime proposedEnd,
  required List<SlotInfo> patientAppointments,
  required List<SlotInfo> doctorAppointments,
}) {
  return hasPatientConflict(
        proposedStart: proposedStart,
        proposedEnd: proposedEnd,
        patientAppointments: patientAppointments,
      ) ||
      hasDoctorConflict(
        proposedStart: proposedStart,
        proposedEnd: proposedEnd,
        doctorAppointments: doctorAppointments,
      );
}
