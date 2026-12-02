import 'dose_item.dart';

abstract interface class ScheduleRepository {
  List<DoseItem> loadToday();

  void recordDose(String doseId, DoseStatus status);
}
