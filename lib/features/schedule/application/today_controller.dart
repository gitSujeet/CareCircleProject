import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sample_schedule_repository.dart';
import '../domain/dose_item.dart';
import '../domain/schedule_repository.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => SampleScheduleRepository(),
);

final todayItemsProvider = NotifierProvider<TodayController, List<DoseItem>>(
  TodayController.new,
);

class TodayController extends Notifier<List<DoseItem>> {
  late ScheduleRepository _repository;

  @override
  List<DoseItem> build() {
    _repository = ref.watch(scheduleRepositoryProvider);
    return _repository.loadToday();
  }

  void record(String id, DoseStatus status) {
    _repository.recordDose(id, status);
    state = _repository.loadToday();
  }
}
