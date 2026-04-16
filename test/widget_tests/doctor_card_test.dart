import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medi_citas/features/doctors/presentation/widgets/doctor_card.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('DoctorCard', () {
    testWidgets('should display doctor name and specialty', (tester) async {
      final availability = createDoctorAvailability();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DoctorCard(
              doctorAvailability: availability,
              onTap: () {},
              onSlotTap: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Dra. Ana López'), findsOneWidget);
      expect(find.text('Cardiología'), findsOneWidget);
    });

    testWidgets('should display doctor rating', (tester) async {
      final availability = createDoctorAvailability();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DoctorCard(
              doctorAvailability: availability,
              onTap: () {},
              onSlotTap: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('4.8'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('should display available slots', (tester) async {
      final availability = createDoctorAvailability();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DoctorCard(
                doctorAvailability: availability,
                onTap: () {},
                onSlotTap: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(
        find.text('Proximos horarios disponibles:'),
        findsOneWidget,
      );
    });

    testWidgets('should call onTap when card is tapped', (tester) async {
      var tapped = false;
      final availability = createDoctorAvailability();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DoctorCard(
              doctorAvailability: availability,
              onTap: () => tapped = true,
              onSlotTap: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Dra. Ana López'));
      expect(tapped, true);
    });
  });
}
