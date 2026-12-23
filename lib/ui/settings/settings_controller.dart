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

  String? get accent => _settings.accent;
  int get goal => _settings.goal;
  SwipeAction get swipeRight => _settings.swipeRight;
  SwipeAction get swipeLeft => _settings.swipeLeft;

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

  Future<void> setAccent(String? name) =>
      _update(_settings.copyWith(accent: () => name));

  Future<void> setGoal(int tasks) => _update(_settings.copyWith(goal: tasks));

  Future<void> setSwipes({SwipeAction? right, SwipeAction? left}) =>
      _update(_settings.copyWith(swipeRight: right, swipeLeft: left));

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
