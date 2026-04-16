enum TimeSlotType {
  temprana,
  regular,
  premium;

  double get multiplier => switch (this) {
        temprana => 1.20,
        regular => 1.00,
        premium => 1.30,
      };

  String get displayName => switch (this) {
        temprana => 'Temprana (6:00 - 8:59)',
        regular => 'Regular (9:00 - 16:59)',
        premium => 'Premium (17:00 - 20:00)',
      };

  String get shortName => switch (this) {
        temprana => 'Temprana',
        regular => 'Regular',
        premium => 'Premium',
      };

  static TimeSlotType fromHour(int hour) {
    if (hour >= 6 && hour < 9) return temprana;
    if (hour >= 9 && hour < 17) return regular;
    return premium;
  }
}
