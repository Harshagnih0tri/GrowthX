import '../../../core/repository/base_repository.dart';
import '../domain/user_profile_model.dart';

class ProfileRepository extends BaseRepository {
  const ProfileRepository();

  /// Fetches the currently authenticated user's own profile.
  Future<UserProfile> getCurrentUser() {
    return execute(() async {
      final response = await dio.get('/users/me');
      return UserProfile.fromJson(response.data as Map<String, dynamic>);
    });
  }
}
