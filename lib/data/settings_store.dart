import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// What a swipe on a task does.
enum SwipeAction { complete, date, priority, move, delete, none }

/// User preferences. [languageCode] null means "follow the device".
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.languageCode,
    this.autoReminder = true,
    this.views = const {},
    this.accent,
    this.goal = 5,
    this.swipeRight = SwipeAction.complete,
    this.swipeLeft = SwipeAction.delete,
  });

  final ThemeMode themeMode;
  final String? languageCode;

  /// Adds a reminder when a task gets a time.
  final bool autoReminder;

  /// Sorting and layout per screen, see `ViewOptions.encode`.
  final Map<String, String> views;

  /// Name of an accent colour; null means the app's own.
  final String? accent;

  /// Tasks to complete per day; 0 turns the goal off.
  final int goal;
  final SwipeAction swipeRight, swipeLeft;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? Function()? languageCode,
    bool? autoReminder,
    Map<String, String>? views,
    String? Function()? accent,
    int? goal,
    SwipeAction? swipeRight,
    SwipeAction? swipeLeft,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    languageCode: languageCode != null ? languageCode() : this.languageCode,
    autoReminder: autoReminder ?? this.autoReminder,
    views: views ?? this.views,
    accent: accent != null ? accent() : this.accent,
    goal: goal ?? this.goal,
    swipeRight: swipeRight ?? this.swipeRight,
    swipeLeft: swipeLeft ?? this.swipeLeft,
  );
}

abstract interface class SettingsStore {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

class PrefsSettingsStore implements SettingsStore {
  static const _theme = 'themeMode', _lang = 'languageCode';
  static const _auto = 'autoReminder', _views = 'views';
  static const _accent = 'accent', _goal = 'goal';
  static const _right = 'swipeRight', _left = 'swipeLeft';

  @override
  Future<AppSettings> load() async {
    final p = await SharedPreferences.getInstance();
    final swipes = SwipeAction.values.asNameMap();
    final theme = ThemeMode.values.asNameMap()[p.getString(_theme)];
    return AppSettings(
      themeMode: theme ?? ThemeMode.system,
      languageCode: p.getString(_lang),
      autoReminder: p.getBool(_auto) ?? true,
      views: {
        for (final entry in p.getStringList(_views) ?? const <String>[])
          if (entry.split('=') case [final key, final view]) key: view,
      },
      accent: p.getString(_accent),
      goal: p.getInt(_goal) ?? 5,
      swipeRight: swipes[p.getString(_right)] ?? SwipeAction.complete,
      swipeLeft: swipes[p.getString(_left)] ?? SwipeAction.delete,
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
    await p.setInt(_goal, s.goal);
    await p.setString(_right, s.swipeRight.name);
    await p.setString(_left, s.swipeLeft.name);
    await (s.accent == null
        ? p.remove(_accent)
        : p.setString(_accent, s.accent!));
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
