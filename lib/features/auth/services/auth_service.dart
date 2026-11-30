import 'dart:developer' as developer;

import 'package:google_sign_in/google_sign_in.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase;
  static const _googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static bool _googleInitialized = false;

  AuthService({SupabaseClient? client})
    : _supabase = client ?? Supabase.instance.client;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signUp(
      data: {'name': name},
      email: email,
      password: password,
    );
    return response.session != null;
  }

  /// Returns true when signed in, false when the user cancelled.
  Future<bool> signInWithGoogle() async {
    if (_googleWebClientId.isEmpty) {
      throw const AuthException('Google sign-in is not configured');
    }

    final googleSignIn = GoogleSignIn.instance;

    try {
      if (!_googleInitialized) {
        await googleSignIn.initialize(serverClientId: _googleWebClientId);
        _googleInitialized = true;
      }

      final account = await googleSignIn.authenticate();
      final idToken = account.authentication.idToken;

      if (idToken == null) {
        throw const AuthException('No ID token received from Google');
      }

      await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );
      return true;
    } on GoogleSignInException catch (e, st) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      developer.log('Google sign-in failed', error: e, stackTrace: st);
      throw const AuthException('Google sign-in failed. Please try again');
    }
  }

  Future<void> signOut() => _supabase.auth.signOut();

  Future<void> resetPassword(String email) =>
      _supabase.auth.resetPasswordForEmail(email);

  Future<UserData?> getUserData() async {
    final user = _supabase.auth.currentUser;

    if (user == null) return null;

    final response = await _supabase
        .from(SupabaseTables.profiles)
        .select()
        .eq(ProfileColumns.id, user.id)
        .maybeSingle();
    if (response == null) return null;
    return UserData.fromMap(response);
  }
}
