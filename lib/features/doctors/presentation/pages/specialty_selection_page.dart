import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_citas/core/enums/specialty.dart';
import 'package:medi_citas/core/utils/format_utils.dart';

class SpecialtySelectionPage extends StatelessWidget {
  const SpecialtySelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MediCitas'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selecciona una especialidad',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Encuentra al especialista que necesitas',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemCount: Specialty.values.length,
                itemBuilder: (context, index) {
                  final specialty = Specialty.values[index];
                  return _SpecialtyCard(specialty: specialty);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecialtyCard extends StatelessWidget {
  final Specialty specialty;

  const _SpecialtyCard({required this.specialty});

  IconData get _iconData => switch (specialty) {
        Specialty.medicinaGeneral => Icons.medical_services,
        Specialty.cardiologia => Icons.favorite,
        Specialty.dermatologia => Icons.face,
        Specialty.pediatria => Icons.child_care,
        Specialty.ortopedia => Icons.accessibility_new,
        Specialty.neurologia => Icons.psychology,
        Specialty.oftalmologia => Icons.visibility,
        Specialty.ginecologia => Icons.local_florist,
      };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/doctors', extra: specialty),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _iconData,
                size: 36,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                specialty.displayName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                formatCurrency(specialty.baseTariff.toDouble()),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
              ),
              Text(
                '${specialty.durationMinutes} min',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
