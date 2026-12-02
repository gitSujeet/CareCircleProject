import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/app_logger.dart';
import '../application/today_controller.dart';
import '../domain/dose_item.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({
    required this.profileId,
    required this.profileName,
    super.key,
  });

  final int profileId;
  final String profileName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(todayItemsProvider(profileId));
    return items.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (error, stackTrace) => Center(
            child: TextButton.icon(
              onPressed: () => ref.invalidate(todayItemsProvider(profileId)),
              icon: const Icon(Icons.refresh),
              label: const Text('Could not load today’s schedule. Try again.'),
            ),
          ),
      data: (items) => _content(context, ref, items),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, List<DoseItem> items) {
    final completed =
        items
            .where(
              (item) =>
                  item.status == DoseStatus.taken ||
                  item.status == DoseStatus.skipped,
            )
            .length;
    final now = DateTime.now();
    final dateLabel =
        '${_weekdays[now.weekday - 1]}, ${_months[now.month - 1]} ${now.day}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          dateLabel,
          style: const TextStyle(
            color: Color(0xFF71807C),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Today, $profileName',
          style: const TextStyle(
            color: Color(0xFF1F302D),
            fontWeight: FontWeight.w700,
            fontSize: 27,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 18),
        _ProgressCard(completed: completed, total: items.length),
        const SizedBox(height: 25),
        Row(
          children: [
            const Text(
              'Your schedule',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              '$completed of ${items.length} done',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF71807C),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final item in items) ...[
          _DoseCard(
            item: item,
            onTaken: () => _recordDose(context, ref, item, DoseStatus.taken),
            onSkipped:
                () => _recordDose(context, ref, item, DoseStatus.skipped),
          ),
          const SizedBox(height: 10),
        ],
        if (items.isEmpty)
          const _InfoNote(
            icon: Icons.info_outline,
            text: 'No reminders yet. Add a medicine to build today’s schedule.',
          )
        else if (completed == items.length)
          const _InfoNote(
            icon: Icons.check_circle_outline,
            text: 'You’re all caught up for now.',
          ),
        const SizedBox(height: 10),
        const _PrivacyNote(),
      ],
    );
  }

  Future<void> _recordDose(
    BuildContext context,
    WidgetRef ref,
    DoseItem dose,
    DoseStatus status,
  ) async {
    try {
      await ref.read(scheduleRepositoryProvider).recordDose(dose, status);
      AppLogger.debug('schedule', 'Dose event saved.');
      ref.invalidate(todayItemsProvider(profileId));
    } catch (error, stackTrace) {
      AppLogger.error(
        'schedule',
        'Saving dose event failed.',
        error,
        stackTrace,
      );
      if (!context.mounted) return;
      // Avoid exposing database details in the user-facing message.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save this update. Try again.')),
      );
    }
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF246E67), Color(0xFF3B9286)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22246E67),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A steady day starts here',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Your reminders at a glance',
                      style: TextStyle(color: Color(0xFFD3ECE6), fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_outline,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                '$completed/$total completed',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.22),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoseCard extends StatelessWidget {
  const _DoseCard({
    required this.item,
    required this.onTaken,
    required this.onSkipped,
  });

  final DoseItem item;
  final VoidCallback onTaken;
  final VoidCallback onSkipped;

  @override
  Widget build(BuildContext context) {
    final isComplete =
        item.status == DoseStatus.taken || item.status == DoseStatus.skipped;
    final statusColor = switch (item.status) {
      DoseStatus.taken => const Color(0xFF31816C),
      DoseStatus.skipped => const Color(0xFF8A6A3A),
      DoseStatus.due => const Color(0xFFCA8240),
      DoseStatus.upcoming => const Color(0xFF70807C),
    };
    final statusLabel = switch (item.status) {
      DoseStatus.taken => 'Taken',
      DoseStatus.skipped => 'Skipped',
      DoseStatus.due => 'Due now',
      DoseStatus.upcoming => 'Upcoming',
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:
              item.status == DoseStatus.due
                  ? const Color(0xFFD6E9E4)
                  : const Color(0xFFE9ECE8),
          width: item.status == DoseStatus.due ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _doseColor(item).withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_doseIcon(item), color: _doseColor(item), size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.detail,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF76827F),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatTime(item.scheduledFor),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (!isComplete) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSkipped,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF5F6E6A),
                      side: const BorderSide(color: Color(0xFFE2E8E4)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Skip', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onTaken,
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Taken', style: TextStyle(fontSize: 12)),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2A8178),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF3EF),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(icon, color: const Color(0xFF347B69), size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
      ],
    ),
  );
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 8, bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.lock_outline, size: 15, color: Color(0xFF7C8985)),
        SizedBox(width: 7),
        Expanded(
          child: Text(
            'Your reminders are private on this device. Follow your prescription or clinician’s instructions.',
            style: TextStyle(
              color: Color(0xFF7C8985),
              height: 1.4,
              fontSize: 10.5,
            ),
          ),
        ),
      ],
    ),
  );
}

IconData _doseIcon(DoseItem item) => Icons.medication_outlined;

Color _doseColor(DoseItem item) => const Color(0xFF538C83);

String _formatTime(DateTime scheduledFor) {
  final hourOfDay = scheduledFor.hour;
  final hour = hourOfDay % 12 == 0 ? 12 : hourOfDay % 12;
  final minute = scheduledFor.minute.toString().padLeft(2, '0');
  final period = hourOfDay < 12 ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
