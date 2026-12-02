enum DoseStatus { upcoming, due, taken, skipped }

class DoseItem {
  const DoseItem({
    required this.id,
    required this.name,
    required this.detail,
    required this.hour,
    required this.minute,
    required this.status,
  });

  final String id;
  final String name;
  final String detail;
  final int hour;
  final int minute;
  final DoseStatus status;

  DoseItem withStatus(DoseStatus value) => DoseItem(
    id: id,
    name: name,
    detail: detail,
    hour: hour,
    minute: minute,
    status: value,
  );
}
