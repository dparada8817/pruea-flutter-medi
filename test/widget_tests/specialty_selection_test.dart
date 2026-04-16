import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/features/doctors/presentation/pages/specialty_selection_page.dart';

void main() {
  group('SpecialtySelectionPage', () {
    testWidgets('should display all 8 specialties', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SpecialtySelectionPage(),
        ),
      );

      for (final specialty in Specialty.values) {
        expect(find.text(specialty.displayName), findsOneWidget);
      }
    });

    testWidgets('should display page title', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SpecialtySelectionPage(),
        ),
      );

      expect(find.text('MediCitas'), findsOneWidget);
      expect(find.text('Selecciona una especialidad'), findsOneWidget);
    });

    testWidgets('should display specialty duration', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SpecialtySelectionPage(),
        ),
      );

      expect(find.text('30 min'), findsWidgets);
      expect(find.text('45 min'), findsWidgets);
      expect(find.text('60 min'), findsWidgets);
    });
  });
}
