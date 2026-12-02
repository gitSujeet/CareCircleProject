import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/app_logger.dart';
import '../application/medicine_providers.dart';
import '../domain/medicine.dart';

class MedicineFormScreen extends ConsumerStatefulWidget {
  const MedicineFormScreen({required this.profileId, this.medicine, super.key});

  final int profileId;
  final Medicine? medicine;

  @override
  ConsumerState<MedicineFormScreen> createState() => _MedicineFormScreenState();
}

class _MedicineFormScreenState extends ConsumerState<MedicineFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _instructionsController;
  late List<MedicineSchedule> _times;
  bool _saving = false;
  String? _error;

  bool get _editing => widget.medicine != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.medicine?.name ?? '');
    _instructionsController = TextEditingController(
      text: widget.medicine?.instructions ?? '',
    );
    _times = [...?widget.medicine?.schedules];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_editing ? 'Edit medicine' : 'Add a medicine'),
      backgroundColor: const Color(0xFFF7F8F5),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const Text(
            'Add the details and reminder times you want to keep track of.',
            style: TextStyle(color: Color(0xFF71807C), height: 1.4),
          ),
          const SizedBox(height: 22),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Medicine name',
              hintText: 'For example, Vitamin D3',
              border: OutlineInputBorder(),
            ),
            validator:
                (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter a name'
                        : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _instructionsController,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              hintText: 'Optional reminder note',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daily reminder times',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                onPressed: _addTime,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add time'),
              ),
            ],
          ),
          if (_times.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8, bottom: 16),
              child: Text(
                'Add at least one time. You can change it later.',
                style: TextStyle(color: Color(0xFF71807C), fontSize: 13),
              ),
            )
          else
            for (final time in _times) _timeTile(time),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2A8178),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child:
                _saving
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : Text(_editing ? 'Save changes' : 'Save medicine'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Use the schedule from the medicine label or your clinician’s instructions. CareCircle does not recommend doses.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF7C8985),
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _timeTile(MedicineSchedule schedule) => Card(
    color: Colors.white,
    elevation: 0,
    child: ListTile(
      leading: const Icon(Icons.alarm_outlined, color: Color(0xFF2A8178)),
      title: Text(
        TimeOfDay(hour: schedule.hour, minute: schedule.minute).format(context),
      ),
      subtitle: const Text('Every day'),
      trailing: IconButton(
        tooltip: 'Remove time',
        onPressed: () => setState(() => _times.remove(schedule)),
        icon: const Icon(Icons.close),
      ),
    ),
  );

  Future<void> _addTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime:
          _times.isEmpty
              ? const TimeOfDay(hour: 8, minute: 0)
              : TimeOfDay(hour: _times.last.hour, minute: _times.last.minute),
    );
    if (selected == null || !mounted) return;
    if (_times.any(
      (time) => time.hour == selected.hour && time.minute == selected.minute,
    )) {
      setState(() => _error = 'That reminder time is already added.');
      return;
    }
    setState(() {
      _error = null;
      _times = [
        ..._times,
        MedicineSchedule(hour: selected.hour, minute: selected.minute),
      ]..sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_times.isEmpty) {
      setState(() => _error = 'Add at least one reminder time.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final existing = widget.medicine;
      await ref
          .read(medicineRepositoryProvider)
          .saveMedicine(
            Medicine(
              id: existing?.id,
              profileId: widget.profileId,
              name: _nameController.text,
              instructions: _instructionsController.text,
              schedules: List.unmodifiable(_times),
            ),
          );
      AppLogger.debug('medicines', 'Medicine saved.');
      if (mounted) Navigator.of(context).pop(true);
    } catch (error, stackTrace) {
      AppLogger.error(
        'medicines',
        'Saving medicine failed.',
        error,
        stackTrace,
      );
      if (mounted) {
        setState(() {
          _saving = false;
          // Detailed failure context stays in the debug log, not the UI.
          _error = 'Could not save. Please try again.';
        });
      }
    }
  }
}
