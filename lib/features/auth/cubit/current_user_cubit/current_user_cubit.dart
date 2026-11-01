import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:social_media_app/features/auth/services/auth_service.dart';

part 'current_user_state.dart';

class CurrentUserCubit extends Cubit<CurrentUserState> {
  final AuthService _authService;

  CurrentUserCubit({AuthService? authService})
    : _authService = authService ?? AuthService(),
      super(const CurrentUserInitial());

  Future<void> load() async {
    try {
      final user = await _authService.getUserData();
      if (isClosed) return;
      emit(user == null ? const CurrentUserUnavailable() : CurrentUserLoaded(user));
    } catch (e, st) {
      log('load current user failed', error: e, stackTrace: st);
      if (!isClosed) emit(const CurrentUserUnavailable());
    }
  }
}
