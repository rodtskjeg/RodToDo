import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences. [languageCode] null means "follow the device".
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.languageCode,
    this.autoReminder = true,
    this.views = const {},
  });

  final ThemeMode themeMode;
  final String? languageCode;

  /// Adds a reminder when a task gets a time.
  final bool autoReminder;

  /// Sorting and layout per screen, see `ViewOptions.encode`.
  final Map<String, String> views;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? Function()? languageCode,
    bool? autoReminder,
    Map<String, String>? views,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    languageCode: languageCode != null ? languageCode() : this.languageCode,
    autoReminder: autoReminder ?? this.autoReminder,
    views: views ?? this.views,
  );
}

abstract interface class SettingsStore {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

class PrefsSettingsStore implements SettingsStore {
  static const _theme = 'themeMode', _lang = 'languageCode';
  static const _auto = 'autoReminder', _views = 'views';

  @override
  Future<AppSettings> load() async {
    final p = await SharedPreferences.getInstance();
    final theme = ThemeMode.values.asNameMap()[p.getString(_theme)];
    return AppSettings(
      themeMode: theme ?? ThemeMode.system,
      languageCode: p.getString(_lang),
      autoReminder: p.getBool(_auto) ?? true,
      views: {
        for (final entry in p.getStringList(_views) ?? const <String>[])
          if (entry.split('=') case [final key, final view]) key: view,
      },
    );
  }

  @override
  Future<void> save(AppSettings s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_theme, s.themeMode.name);
    await p.setBool(_auto, s.autoReminder);
    await p.setStringList(_views, [
      for (final e in s.views.entries) '${e.key}=${e.value}',
    ]);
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
