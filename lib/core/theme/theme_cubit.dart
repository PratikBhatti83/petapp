import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages light/dark theme toggle with persistence.
class ThemeCubit extends Cubit<ThemeMode> {
  final SharedPreferences _prefs;
  static const _key = 'is_dark_mode';

  ThemeCubit(this._prefs)
      : super(_prefs.getBool(_key) == true ? ThemeMode.dark : ThemeMode.light);

  void toggleTheme() {
    final next = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _prefs.setBool(_key, next == ThemeMode.dark);
    emit(next);
  }

  bool get isDark => state == ThemeMode.dark;
}
