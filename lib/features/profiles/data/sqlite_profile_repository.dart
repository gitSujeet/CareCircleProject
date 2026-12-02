import '../../../core/database/app_database.dart';
import '../domain/care_profile.dart';
import '../domain/profile_repository.dart';

class SqliteProfileRepository implements ProfileRepository {
  SqliteProfileRepository(this._databaseFuture);

  final Future<AppDatabase> _databaseFuture;

  @override
  Future<List<CareProfile>> getProfiles() async {
    final database = await _databaseFuture;
    final rows = await database.query('profiles', orderBy: 'id');
    return rows.map(CareProfile.fromMap).toList(growable: false);
  }

  @override
  Future<CareProfile> addProfile(String displayName) async {
    final now = DateTime.now();
    final database = await _databaseFuture;
    final id = await database.insert('profiles', {
      'display_name': displayName.trim(),
      'created_at': now.toIso8601String(),
    });
    return CareProfile(id: id, displayName: displayName.trim(), createdAt: now);
  }
}
