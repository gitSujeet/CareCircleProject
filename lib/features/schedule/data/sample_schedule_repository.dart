import '../domain/dose_item.dart';
import '../domain/schedule_repository.dart';

class SampleScheduleRepository implements ScheduleRepository {
  final List<DoseItem> _items = [
    const DoseItem(
      id: 'vitamin-d',
      name: 'Vitamin D3',
      detail: '1 softgel · After breakfast',
      hour: 8,
      minute: 0,
      status: DoseStatus.taken,
    ),
    const DoseItem(
      id: 'morning-tablet',
      name: 'Morning tablet',
      detail: '1 tablet · With food',
      hour: 9,
      minute: 30,
      status: DoseStatus.due,
    ),
    const DoseItem(
      id: 'calcium',
      name: 'Calcium',
      detail: '1 tablet · After lunch',
      hour: 13,
      minute: 0,
      status: DoseStatus.upcoming,
    ),
    const DoseItem(
      id: 'evening-tablet',
      name: 'Evening tablet',
      detail: '1 tablet · After dinner',
      hour: 20,
      minute: 0,
      status: DoseStatus.upcoming,
    ),
  ];

  @override
  List<DoseItem> loadToday() => List.unmodifiable(_items);

  @override
  void recordDose(String doseId, DoseStatus status) {
    final index = _items.indexWhere((item) => item.id == doseId);
    if (index == -1) return;
    _items[index] = _items[index].withStatus(status);
  }
}
