import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final SharedPreferences _prefs;

  ThemeCubit(SharedPreferences prefs) : _prefs = prefs, super(_readSaved(prefs));

  static const String _key = 'theme_mode';

  static ThemeMode _readSaved(SharedPreferences prefs) {
    final saved = prefs.getString(_key);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    await _prefs.setString(_key, mode.name);
  }
}
