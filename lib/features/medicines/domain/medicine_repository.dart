import 'medicine.dart';

abstract interface class MedicineRepository {
  Future<List<Medicine>> getMedicines(int profileId);

  Future<void> saveMedicine(Medicine medicine);

  Future<void> archiveMedicine(int medicineId);
}
