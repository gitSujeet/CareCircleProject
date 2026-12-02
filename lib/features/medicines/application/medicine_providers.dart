import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/sqlite_medicine_repository.dart';
import '../domain/medicine.dart';
import '../domain/medicine_repository.dart';

final medicineRepositoryProvider = Provider<MedicineRepository>(
  (ref) => SqliteMedicineRepository(ref.watch(appDatabaseProvider)),
);

final medicinesProvider = FutureProvider.family<List<Medicine>, int>((
  ref,
  profileId,
) {
  return ref.watch(medicineRepositoryProvider).getMedicines(profileId);
});
