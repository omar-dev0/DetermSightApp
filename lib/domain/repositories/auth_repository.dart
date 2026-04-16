import '../entities/user_profile.dart';

/// Session and account boundary. Demo stores passwords locally — use a real backend in production.
abstract class AuthRepository {
  bool get isSignedIn;

  UserProfile? get currentProfile;

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({
    required String email,
    required String password,
    required UserProfile profile,
  });

  Future<void> signOut();

  Future<void> saveProfile(UserProfile profile);
}
