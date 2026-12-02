enum DoseStatus { upcoming, due, taken, skipped }

class DoseItem {
  const DoseItem({
    required this.scheduleId,
    required this.name,
    required this.detail,
    required this.scheduledFor,
    required this.status,
  });

  final int scheduleId;
  final String name;
  final String detail;
  final DateTime scheduledFor;
  final DoseStatus status;
}
