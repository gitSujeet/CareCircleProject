import 'dose_item.dart';

abstract interface class ScheduleRepository {
  Future<List<DoseItem>> getToday(int profileId, DateTime day);

  Future<void> recordDose(DoseItem dose, DoseStatus status);
}
