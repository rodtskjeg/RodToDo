import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences. [languageCode] null means "follow the device".
class AppSettings {
  const AppSettings({this.themeMode = ThemeMode.system, this.languageCode});

  final ThemeMode themeMode;
  final String? languageCode;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? Function()? languageCode,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    languageCode: languageCode != null ? languageCode() : this.languageCode,
  );
}

abstract interface class SettingsStore {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

class PrefsSettingsStore implements SettingsStore {
  static const _theme = 'themeMode', _lang = 'languageCode';

  @override
  Future<AppSettings> load() async {
    final p = await SharedPreferences.getInstance();
    final theme = ThemeMode.values.asNameMap()[p.getString(_theme)];
    return AppSettings(
      themeMode: theme ?? ThemeMode.system,
      languageCode: p.getString(_lang),
    );
  }

  @override
  Future<void> save(AppSettings s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_theme, s.themeMode.name);
    if (s.languageCode == null) {
      await p.remove(_lang);
    } else {
      await p.setString(_lang, s.languageCode!);
    }
  }
}

/// Keeps settings in memory; for tests.
class MemorySettingsStore implements SettingsStore {
  MemorySettingsStore([this.settings = const AppSettings()]);
  AppSettings settings;

  @override
  Future<AppSettings> load() async => settings;

  @override
  Future<void> save(AppSettings s) async => settings = s;
}
