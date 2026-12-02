import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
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
  Future<List<CareProfile>> build() {
    _repository = ref.watch(profileRepositoryProvider);
    return _repository.getProfiles();
  }

  Future<CareProfile> addProfile(String displayName) async {
    final profile = await _repository.addProfile(displayName);
    state = AsyncData(await _repository.getProfiles());
    return profile;
  }
}
