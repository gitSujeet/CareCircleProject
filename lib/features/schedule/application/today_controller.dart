import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/logging/app_logger.dart';
import '../data/sqlite_schedule_repository.dart';
import '../domain/dose_item.dart';
import '../domain/schedule_repository.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => SqliteScheduleRepository(ref.watch(appDatabaseProvider)),
);

final todayItemsProvider = FutureProvider.family<List<DoseItem>, int>((
  ref,
  profileId,
) async {
  try {
    return await ref
        .watch(scheduleRepositoryProvider)
        .getToday(profileId, DateTime.now());
  } catch (error, stackTrace) {
    AppLogger.error(
      'schedule',
      'Loading today’s schedule failed.',
      error,
      stackTrace,
    );
    rethrow;
  }
});
