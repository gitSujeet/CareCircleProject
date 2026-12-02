import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profiles/domain/care_profile.dart';
import '../../schedule/application/today_controller.dart';
import '../application/medicine_providers.dart';
import '../domain/medicine.dart';
import 'medicine_form_screen.dart';

class MedicinesScreen extends ConsumerWidget {
  const MedicinesScreen({required this.profile, super.key});

  final CareProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicines = ref.watch(medicinesProvider(profile.id));
    return medicines.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (error, stackTrace) => _LoadError(
            onRetry: () {
              ref.invalidate(medicinesProvider(profile.id));
            },
          ),
      data:
          (items) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Text(
                'Medicines',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Schedules for ${profile.displayName}',
                style: const TextStyle(color: Color(0xFF71807C)),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => _openForm(context, ref),
                icon: const Icon(Icons.add),
                label: const Text('Add a medicine'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2A8178),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 18),
              if (items.isEmpty)
                const _EmptyMedicines()
              else
                for (final medicine in items) ...[
                  _MedicineCard(
                    medicine: medicine,
                    onTap: () => _openForm(context, ref, medicine: medicine),
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 8),
              const Text(
                'Enter schedules from the medicine label or your clinician’s instructions.',
                style: TextStyle(
                  color: Color(0xFF7C8985),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    Medicine? medicine,
  }) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder:
            (_) =>
                MedicineFormScreen(profileId: profile.id, medicine: medicine),
      ),
    );
    if (saved == true) {
      ref.invalidate(medicinesProvider(profile.id));
      // Today's schedule is cached separately from the medicine list.
      ref.invalidate(todayItemsProvider(profile.id));
    }
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.medicine, required this.onTap});

  final Medicine medicine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xFFE9ECE8)),
    ),
    child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFE5F0ED),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.medication_outlined, color: Color(0xFF2A8178)),
      ),
      title: Text(
        medicine.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          medicine.schedules.isEmpty
              ? (medicine.instructions.isEmpty
                  ? 'No reminder times'
                  : medicine.instructions)
              : medicine.schedules.map(_formatSchedule).join(' · '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: Color(0xFF71807C)),
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFF84908D)),
    ),
  );
}

class _EmptyMedicines extends StatelessWidget {
  const _EmptyMedicines();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFE9ECE8)),
    ),
    child: const Column(
      children: [
        Icon(Icons.medication_outlined, size: 34, color: Color(0xFF6C837F)),
        SizedBox(height: 10),
        Text(
          'No medicines added yet',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 5),
        Text(
          'Add a medicine and its reminder times to see them here and on Today.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF71807C), height: 1.4),
        ),
      ],
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Could not load medicines.'),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}

String _formatSchedule(MedicineSchedule schedule) {
  final hour = schedule.hour % 12 == 0 ? 12 : schedule.hour % 12;
  final minute = schedule.minute.toString().padLeft(2, '0');
  final period = schedule.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $period';
}
