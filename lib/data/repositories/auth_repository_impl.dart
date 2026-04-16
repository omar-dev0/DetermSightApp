import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';

/// Local demo auth. Passwords are stored in plain text — replace with secure auth for production.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  static const _kAccounts = 'show_way_auth_accounts_v1';
  static const _kSession = 'show_way_auth_session_email_v1';

  Map<String, dynamic> _readAccounts() {
    final raw = _prefs.getString(_kAccounts);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return <String, dynamic>{};
    return Map<String, dynamic>.from(decoded);
  }

  Future<void> _writeAccounts(Map<String, dynamic> accounts) async {
    await _prefs.setString(_kAccounts, jsonEncode(accounts));
  }

  @override
  bool get isSignedIn {
    final email = _prefs.getString(_kSession);
    if (email == null || email.isEmpty) return false;
    return _readAccounts().containsKey(email);
  }

  @override
  UserProfile? get currentProfile {
    final email = _prefs.getString(_kSession);
    if (email == null) return null;
    final accounts = _readAccounts();
    final entry = accounts[email];
    if (entry is! Map<String, dynamic>) return null;
    final profileJson = entry['profile'];
    if (profileJson is! Map<String, dynamic>) return null;
    return UserProfile.fromJson(profileJson);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final key = email.trim().toLowerCase();
    if (key.isEmpty || password.isEmpty) {
      throw StateError('Email and password are required.');
    }
    final accounts = _readAccounts();
    final entry = accounts[key];
    if (entry is! Map<String, dynamic>) {
      throw StateError(
        'No account found for this email. Create an account first.',
      );
    }
    final stored = entry['password'] as String? ?? '';
    if (stored != password) {
      throw StateError(
        'Incorrect password. Try again or reset with your provider when available.',
      );
    }
    await _prefs.setString(_kSession, key);
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required UserProfile profile,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final key = email.trim().toLowerCase();
    if (key.isEmpty || password.length < 6) {
      throw StateError(
        'Use a valid email and a password with at least six characters.',
      );
    }
    if (key != profile.email.trim().toLowerCase()) {
      throw StateError('Email on the account and profile must match.');
    }
    final accounts = _readAccounts();
    if (accounts.containsKey(key)) {
      throw StateError(
        'An account already exists for this email. Sign in instead.',
      );
    }
    final merged = UserProfile(
      email: key,
      displayName: profile.displayName,
      userPhone: profile.userPhone,
      emergencyContactName: profile.emergencyContactName,
      emergencyContactRelationship: profile.emergencyContactRelationship,
      emergencyContactPhone: profile.emergencyContactPhone,
      secondaryEmergencyName: profile.secondaryEmergencyName,
      secondaryEmergencyPhone: profile.secondaryEmergencyPhone,
      visualConditionDescription: profile.visualConditionDescription,
      mobilityAid: profile.mobilityAid,
      prefersExtraVerbalDetail: profile.prefersExtraVerbalDetail,
      prefersReducedMotionUi: profile.prefersReducedMotionUi,
      allergiesOrMedicalNotes: profile.allergiesOrMedicalNotes,
    );
    accounts[key] = {'password': password, 'profile': merged.toJson()};
    await _writeAccounts(accounts);
    await _prefs.setString(_kSession, key);
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    await _prefs.remove(_kSession);
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    final session = _prefs.getString(_kSession);
    if (session == null) {
      throw StateError('Not signed in.');
    }
    final accounts = _readAccounts();
    final entry = accounts[session];
    if (entry is! Map<String, dynamic>) {
      throw StateError('Account data is missing.');
    }
    final updated = profile.copyWith(email: session);
    accounts[session] = {
      'password': entry['password'],
      'profile': updated.toJson(),
    };
    await _writeAccounts(accounts);
  }
}
