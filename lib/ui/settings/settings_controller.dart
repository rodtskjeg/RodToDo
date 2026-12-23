import 'package:material_ui/material_ui.dart';

import '../../data/settings_store.dart';
import '../../domain/view_options.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._store);

  final SettingsStore _store;
  AppSettings _settings = const AppSettings();

  ThemeMode get themeMode => _settings.themeMode;
  Locale? get locale =>
      _settings.languageCode == null ? null : Locale(_settings.languageCode!);
  String? get languageCode => _settings.languageCode;

  bool get autoReminder => _settings.autoReminder;

  Future<void> load() async {
    try {
      _settings = await _store.load();
    } catch (_) {
      _settings = const AppSettings(); // Defaults are fine if prefs fail.
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _update(_settings.copyWith(themeMode: mode));

  Future<void> setLanguage(String? code) =>
      _update(_settings.copyWith(languageCode: () => code));

  Future<void> setAutoReminder(bool on) =>
      _update(_settings.copyWith(autoReminder: on));

  /// How the screen [key] shows its tasks.
  ViewOptions viewOf(String key) => ViewOptions.decode(_settings.views[key]);

  Future<void> setView(String key, ViewOptions view) => _update(
    _settings.copyWith(views: {..._settings.views, key: view.encode()}),
  );

  Future<void> _update(AppSettings s) async {
    _settings = s;
    notifyListeners();
    try {
      await _store.save(s);
    } catch (_) {
      // The choice still applies for this session.
    }
  }
}
