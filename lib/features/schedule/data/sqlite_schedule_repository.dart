import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/dose_item.dart';
import '../domain/schedule_repository.dart';

class SqliteScheduleRepository implements ScheduleRepository {
  SqliteScheduleRepository(this._databaseFuture);

  final Future<AppDatabase> _databaseFuture;

  @override
  Future<List<DoseItem>> getToday(int profileId, DateTime day) async {
    final database = await _databaseFuture;
    final date = DateTime(day.year, day.month, day.day);
    final rows = await database.rawQuery(
      '''
      SELECT
        s.id AS schedule_id,
        m.name AS medicine_name,
        m.instructions AS instructions,
        s.hour AS hour,
        s.minute AS minute,
        e.status AS event_status
      FROM dose_schedules s
      INNER JOIN medicines m ON m.id = s.medicine_id
      LEFT JOIN dose_events e
        ON e.schedule_id = s.id AND e.scheduled_for = ?
      WHERE m.profile_id = ? AND m.is_active = 1 AND s.is_enabled = 1
      ORDER BY s.hour, s.minute
      ''',
      [date.toIso8601String(), profileId],
    );

    final now = DateTime.now();
    return rows
        .map((row) {
          final hour = row['hour']! as int;
          final minute = row['minute']! as int;
          final scheduledFor = DateTime(
            date.year,
            date.month,
            date.day,
            hour,
            minute,
          );
          final storedStatus = row['event_status'] as String?;
          final status =
              storedStatus == null
                  ? (scheduledFor.isAfter(now)
                      ? DoseStatus.upcoming
                      : DoseStatus.due)
                  : DoseStatus.values.byName(storedStatus);
          final instructions = row['instructions'] as String? ?? '';
          return DoseItem(
            scheduleId: row['schedule_id']! as int,
            name: row['medicine_name']! as String,
            detail: instructions,
            scheduledFor: scheduledFor,
            status: status,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<void> recordDose(DoseItem dose, DoseStatus status) async {
    if (status != DoseStatus.taken && status != DoseStatus.skipped) return;
    final database = await _databaseFuture;
    final day = DateTime(
      dose.scheduledFor.year,
      dose.scheduledFor.month,
      dose.scheduledFor.day,
    );
    await database.insert('dose_events', {
      'schedule_id': dose.scheduleId,
      'scheduled_for': day.toIso8601String(),
      'status': status.name,
      'recorded_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
