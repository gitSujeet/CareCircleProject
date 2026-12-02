import '../../../core/database/app_database.dart';
import '../domain/medicine.dart';
import '../domain/medicine_repository.dart';

class SqliteMedicineRepository implements MedicineRepository {
  SqliteMedicineRepository(this._databaseFuture);

  final Future<AppDatabase> _databaseFuture;

  @override
  Future<List<Medicine>> getMedicines(int profileId) async {
    final database = await _databaseFuture;
    final medicineRows = await database.query(
      'medicines',
      where: 'profile_id = ? AND is_active = 1',
      whereArgs: [profileId],
      orderBy: 'name COLLATE NOCASE',
    );

    final medicines = <Medicine>[];
    for (final row in medicineRows) {
      final id = row['id']! as int;
      final scheduleRows = await database.query(
        'dose_schedules',
        where: 'medicine_id = ? AND is_enabled = 1',
        whereArgs: [id],
        orderBy: 'hour, minute',
      );
      medicines.add(
        Medicine(
          id: id,
          profileId: row['profile_id']! as int,
          name: row['name']! as String,
          instructions: row['instructions'] as String? ?? '',
          isActive: (row['is_active']! as int) == 1,
          schedules: scheduleRows
              .map(
                (schedule) => MedicineSchedule(
                  id: schedule['id']! as int,
                  hour: schedule['hour']! as int,
                  minute: schedule['minute']! as int,
                  isEnabled: (schedule['is_enabled']! as int) == 1,
                ),
              )
              .toList(growable: false),
        ),
      );
    }
    return medicines;
  }

  @override
  Future<void> saveMedicine(Medicine medicine) async {
    final database = await _databaseFuture;
    await database.transaction((transaction) async {
      int medicineId;
      if (medicine.id == null) {
        medicineId = await transaction.insert('medicines', {
          'profile_id': medicine.profileId,
          'name': medicine.name.trim(),
          'instructions': medicine.instructions.trim(),
          'is_active': medicine.isActive ? 1 : 0,
          'created_at': DateTime.now().toIso8601String(),
        });
      } else {
        medicineId = medicine.id!;
        await transaction.update(
          'medicines',
          {
            'name': medicine.name.trim(),
            'instructions': medicine.instructions.trim(),
            'is_active': medicine.isActive ? 1 : 0,
          },
          where: 'id = ?',
          whereArgs: [medicineId],
        );
      }

      final storedSchedules =
          medicine.id == null
              ? <Map<String, Object?>>[]
              : await transaction.query(
                'dose_schedules',
                where: 'medicine_id = ? AND is_enabled = 1',
                whereArgs: [medicineId],
              );
      final retainedIds =
          medicine.schedules
              .map((schedule) => schedule.id)
              .whereType<int>()
              .toSet();
      for (final stored in storedSchedules) {
        final scheduleId = stored['id']! as int;
        if (!retainedIds.contains(scheduleId)) {
          await transaction.update(
            'dose_schedules',
            {'is_enabled': 0},
            where: 'id = ?',
            whereArgs: [scheduleId],
          );
        }
      }
      for (final schedule in medicine.schedules) {
        final values = {
          'hour': schedule.hour,
          'minute': schedule.minute,
          'is_enabled': schedule.isEnabled ? 1 : 0,
        };
        if (schedule.id == null) {
          await transaction.insert('dose_schedules', {
            ...values,
            'medicine_id': medicineId,
          });
        } else {
          await transaction.update(
            'dose_schedules',
            values,
            where: 'id = ? AND medicine_id = ?',
            whereArgs: [schedule.id, medicineId],
          );
        }
      }
    });
  }

  @override
  Future<void> archiveMedicine(int medicineId) async {
    final database = await _databaseFuture;
    await database.update(
      'medicines',
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [medicineId],
    );
  }
}
