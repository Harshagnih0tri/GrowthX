import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/user_profile_model.dart';
import 'profile_repository.dart';

/// The signed-in user's own profile (name/email). autoDispose so a fresh
/// fetch runs every time the Profile screen (or anything else watching
/// this) mounts, instead of showing whichever account was logged in the
/// last time this provider happened to be created.
final currentUserProvider = FutureProvider.autoDispose<UserProfile>((ref) {
  return const ProfileRepository().getCurrentUser();
});
