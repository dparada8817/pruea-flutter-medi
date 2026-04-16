enum AppointmentStatus {
  agendada,
  confirmada,
  enCurso,
  completada,
  cancelada,
  noAsistio;

  String get displayName => switch (this) {
        agendada => 'Agendada',
        confirmada => 'Confirmada',
        enCurso => 'En Curso',
        completada => 'Completada',
        cancelada => 'Cancelada',
        noAsistio => 'No Asistió',
      };

  bool canTransitionTo(AppointmentStatus target) => switch (this) {
        agendada => target == confirmada || target == cancelada,
        confirmada =>
          target == enCurso || target == cancelada || target == noAsistio,
        enCurso => target == completada,
        completada => false,
        cancelada => false,
        noAsistio => false,
      };

  bool get isTerminal =>
      this == completada || this == cancelada || this == noAsistio;

  bool get isCancellable => this == agendada || this == confirmada;
}
