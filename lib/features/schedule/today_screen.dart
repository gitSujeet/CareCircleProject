import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DoseStatus { upcoming, due, taken, skipped }

class DoseItem {
  const DoseItem({
    required this.id,
    required this.name,
    required this.detail,
    required this.time,
    required this.status,
    this.icon = Icons.medication_outlined,
    this.color = const Color(0xFF538C83),
  });

  final String id;
  final String name;
  final String detail;
  final TimeOfDay time;
  final DoseStatus status;
  final IconData icon;
  final Color color;

  DoseItem withStatus(DoseStatus value) => DoseItem(
    id: id,
    name: name,
    detail: detail,
    time: time,
    status: value,
    icon: icon,
    color: color,
  );
}

final todayItemsProvider =
    NotifierProvider<TodayItemsController, List<DoseItem>>(
      TodayItemsController.new,
    );

class TodayItemsController extends Notifier<List<DoseItem>> {
  @override
  List<DoseItem> build() => [
    const DoseItem(
      id: 'vitamin-d',
      name: 'Vitamin D3',
      detail: '1 softgel · After breakfast',
      time: TimeOfDay(hour: 8, minute: 0),
      status: DoseStatus.taken,
      icon: Icons.wb_sunny_outlined,
      color: Color(0xFFE4A644),
    ),
    const DoseItem(
      id: 'morning-tablet',
      name: 'Morning tablet',
      detail: '1 tablet · With food',
      time: TimeOfDay(hour: 9, minute: 30),
      status: DoseStatus.due,
      icon: Icons.medication_outlined,
      color: Color(0xFF5B8FC8),
    ),
    const DoseItem(
      id: 'calcium',
      name: 'Calcium',
      detail: '1 tablet · After lunch',
      time: TimeOfDay(hour: 13, minute: 0),
      status: DoseStatus.upcoming,
      icon: Icons.spa_outlined,
      color: Color(0xFF8B78B8),
    ),
    const DoseItem(
      id: 'evening-tablet',
      name: 'Evening tablet',
      detail: '1 tablet · After dinner',
      time: TimeOfDay(hour: 20, minute: 0),
      status: DoseStatus.upcoming,
      icon: Icons.nightlight_outlined,
      color: Color(0xFF6781A6),
    ),
  ];

  void record(String id, DoseStatus status) {
    state = [
      for (final item in state)
        if (item.id == id) item.withStatus(status) else item,
    ];
  }
}

class TodayScreen extends ConsumerWidget {
  const TodayScreen({required this.profileName, super.key});

  final String profileName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(todayItemsProvider);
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
            onTaken:
                () => ref
                    .read(todayItemsProvider.notifier)
                    .record(item.id, DoseStatus.taken),
            onSkipped:
                () => ref
                    .read(todayItemsProvider.notifier)
                    .record(item.id, DoseStatus.skipped),
          ),
          const SizedBox(height: 10),
        ],
        if (completed == items.length)
          const _InfoNote(
            icon: Icons.check_circle_outline,
            text: 'You’re all caught up for now.',
          ),
        const SizedBox(height: 10),
        const _PrivacyNote(),
      ],
    );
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
                  color: item.color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, color: item.color, size: 23),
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
                    _formatTime(item.time),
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

String _formatTime(TimeOfDay time) {
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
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
