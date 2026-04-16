import 'package:flutter/material.dart';
import 'package:medi_citas/core/enums/time_slot_type.dart';
import 'package:medi_citas/core/theme/app_theme.dart';
import 'package:medi_citas/core/utils/format_utils.dart';
import 'package:medi_citas/features/doctors/domain/entities/doctor_availability.dart';

class DoctorCard extends StatelessWidget {
  final DoctorAvailability doctorAvailability;
  final void Function() onTap;
  final void Function(DateTime slot) onSlotTap;

  const DoctorCard({
    super.key,
    required this.doctorAvailability,
    required this.onTap,
    required this.onSlotTap,
  });

  @override
  Widget build(BuildContext context) {
    final doctor = doctorAvailability.doctor;
    final slots = doctorAvailability.nextAvailableSlots;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Text(
                      doctor.fullName.substring(0, 2).toUpperCase(),
                      style: TextStyle(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.fullName,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        Text(
                          doctor.specialty.displayName,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colorScheme.outline,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, size: 18, color: Colors.amber.shade700),
                      const SizedBox(width: 2),
                      Text(
                        doctor.rating.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
              if (slots.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Proximos horarios disponibles:',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: slots.map((slot) {
                    final type = TimeSlotType.fromHour(slot.hour);
                    return ActionChip(
                      label: Text(
                        '${formatDate(slot)} ${formatTime(slot)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: AppTheme.slotTypeColor(type.name)
                          .withValues(alpha: 0.2),
                      side: BorderSide(
                        color: AppTheme.slotTypeColor(type.name),
                      ),
                      onPressed: () => onSlotTap(slot),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
