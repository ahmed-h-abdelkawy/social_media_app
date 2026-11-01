import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase;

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
