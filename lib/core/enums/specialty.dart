enum Specialty {
  medicinaGeneral,
  cardiologia,
  dermatologia,
  pediatria,
  ortopedia,
  neurologia,
  oftalmologia,
  ginecologia;

  int get baseTariff => switch (this) {
        medicinaGeneral => 50000,
        cardiologia => 85000,
        dermatologia => 70000,
        pediatria => 55000,
        ortopedia => 80000,
        neurologia => 95000,
        oftalmologia => 65000,
        ginecologia => 75000,
      };

  int get durationMinutes => switch (this) {
        medicinaGeneral => 30,
        cardiologia => 45,
        dermatologia => 30,
        pediatria => 30,
        ortopedia => 45,
        neurologia => 60,
        oftalmologia => 30,
        ginecologia => 45,
      };

  String get displayName => switch (this) {
        medicinaGeneral => 'Medicina General',
        cardiologia => 'Cardiología',
        dermatologia => 'Dermatología',
        pediatria => 'Pediatría',
        ortopedia => 'Ortopedia',
        neurologia => 'Neurología',
        oftalmologia => 'Oftalmología',
        ginecologia => 'Ginecología',
      };

  String get icon => switch (this) {
        medicinaGeneral => '🩺',
        cardiologia => '❤️',
        dermatologia => '🧴',
        pediatria => '👶',
        ortopedia => '🦴',
        neurologia => '🧠',
        oftalmologia => '👁️',
        ginecologia => '🌸',
      };
}
