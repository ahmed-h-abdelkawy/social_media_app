import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:social_media_app/features/auth/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit({AuthService? authService})
    : _authService = authService ?? AuthService(),
      super(const AuthInitial());

  static const _genericError = 'Something went wrong. Please try again';

  void _emitIfOpen(AuthState state) {
    if (!isClosed) emit(state);
  }

  void _handleError(Object error, StackTrace stackTrace) {
    if (error is AuthException) {
      _emitIfOpen(AuthFailure(error.message));
      return;
    }
    developer.log('Auth error', error: error, stackTrace: stackTrace);
    _emitIfOpen(const AuthFailure(_genericError));
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      await _authService.signInWithEmail(email: email.trim(), password: password);
      _emitIfOpen(const AuthSuccess());
    } catch (e, st) {
      _handleError(e, st);
    }
  }

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final hasSession = await _authService.signUpWithEmail(
        name: name.trim(),
        email: email.trim(),
        password: password,
      );
      _emitIfOpen(
        hasSession ? const AuthSuccess() : const AuthEmailConfirmationRequired(),
      );
    } catch (e, st) {
      _handleError(e, st);
    }
  }

  Future<void> signInWithGoogle() async {
    emit(const AuthLoading());
    try {
      final signedIn = await _authService.signInWithGoogle();
      _emitIfOpen(signedIn ? const AuthSuccess() : const AuthInitial());
    } catch (e, st) {
      _handleError(e, st);
    }
  }

  Future<void> signOut() async {
    emit(const AuthLoading());
    try {
      await _authService.signOut();
      _emitIfOpen(const AuthSignedOut());
    } catch (e, st) {
      _handleError(e, st);
    }
  }

  Future<void> resetPassword(String email) async {
    emit(const AuthLoading());
    try {
      await _authService.resetPassword(email);
      _emitIfOpen(const AuthPasswordResetEmailSent());
    } catch (e, st) {
      _handleError(e, st);
    }
  }

  Future<void> getUserData() async {
    emit(const AuthLoading());
    try {
      final user = await _authService.getUserData();
      _emitIfOpen(
        user == null ? const AuthUnauthenticated() : AuthAuthenticated(user),
      );
    } catch (e, st) {
      developer.log('getUserData failed', error: e, stackTrace: st);
      _emitIfOpen(const AuthUnauthenticated());
    }
  }
}
