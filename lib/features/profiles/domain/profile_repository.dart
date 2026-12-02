import 'care_profile.dart';

abstract interface class ProfileRepository {
  Future<List<CareProfile>> getProfiles();

  Future<CareProfile> addProfile(String displayName);
}
