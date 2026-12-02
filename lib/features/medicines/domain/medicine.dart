class MedicineSchedule {
  const MedicineSchedule({
    this.id,
    required this.hour,
    required this.minute,
    this.isEnabled = true,
  });

  final int? id;
  final int hour;
  final int minute;
  final bool isEnabled;
}

class Medicine {
  const Medicine({
    this.id,
    required this.profileId,
    required this.name,
    this.instructions = '',
    this.isActive = true,
    this.schedules = const [],
  });

  final int? id;
  final int profileId;
  final String name;
  final String instructions;
  final bool isActive;
  final List<MedicineSchedule> schedules;
}
