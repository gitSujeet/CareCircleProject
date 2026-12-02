import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/logging/app_logger.dart';
import '../data/sqlite_medicine_repository.dart';
import '../domain/medicine.dart';
import '../domain/medicine_repository.dart';

final medicineRepositoryProvider = Provider<MedicineRepository>(
  (ref) => SqliteMedicineRepository(ref.watch(appDatabaseProvider)),
);

final medicinesProvider = FutureProvider.family<List<Medicine>, int>((
  ref,
  profileId,
) async {
  try {
    return await ref.watch(medicineRepositoryProvider).getMedicines(profileId);
  } catch (error, stackTrace) {
    AppLogger.error(
      'medicines',
      'Loading medicines failed.',
      error,
      stackTrace,
    );
    rethrow;
  }
});
