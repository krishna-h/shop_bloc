import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// ViewModel for the app's appearance: System / Light / Dark.
/// The choice is saved, so the app opens in the same mode next time.
class ThemeViewModel extends Cubit<ThemeMode> {
  static const _key = 'theme_mode';

  /// Null in tests (nothing is saved then).
  final SharedPreferences? prefs;

  ThemeViewModel([this.prefs]) : super(_read(prefs));

  static ThemeMode _read(SharedPreferences? prefs) {
    final saved = prefs?.getString(_key);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  void setMode(ThemeMode mode) {
    emit(mode);
    prefs?.setString(_key, mode.name);
  }
}
