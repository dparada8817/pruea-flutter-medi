import 'package:medi_citas/core/enums/appointment_status.dart';

bool isValidTransition(AppointmentStatus from, AppointmentStatus to) {
  return from.canTransitionTo(to);
}

List<AppointmentStatus> getValidTransitions(AppointmentStatus current) {
  return AppointmentStatus.values
      .where((target) => current.canTransitionTo(target))
      .toList();
}
