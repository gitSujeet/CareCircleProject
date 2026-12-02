import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/logging/app_logger.dart';
import '../data/sqlite_profile_repository.dart';
import '../domain/care_profile.dart';
import '../domain/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SqliteProfileRepository(ref.watch(appDatabaseProvider)),
);

final profilesProvider =
    AsyncNotifierProvider<ProfilesController, List<CareProfile>>(
      ProfilesController.new,
    );

class ProfilesController extends AsyncNotifier<List<CareProfile>> {
  late ProfileRepository _repository;

  @override
  Future<List<CareProfile>> build() async {
    _repository = ref.watch(profileRepositoryProvider);
    try {
      return await _repository.getProfiles();
    } catch (error, stackTrace) {
      AppLogger.error(
        'profiles',
        'Loading profiles failed.',
        error,
        stackTrace,
      );
      rethrow;
    }
  }

  Future<CareProfile> addProfile(String displayName) async {
    try {
      final profile = await _repository.addProfile(displayName);
      state = AsyncData(await _repository.getProfiles());
      AppLogger.debug('profiles', 'Profile saved.');
      return profile;
    } catch (error, stackTrace) {
      AppLogger.error('profiles', 'Saving profile failed.', error, stackTrace);
      rethrow;
    }
  }
}
