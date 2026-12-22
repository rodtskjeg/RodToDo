import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:to_do_app/data/settings_store.dart';
import 'package:to_do_app/ui/settings/settings_controller.dart';

void main() {
  test('stores theme and language in shared preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final c = SettingsController(PrefsSettingsStore());
    await c.load();
    expect(c.themeMode, ThemeMode.system);
    expect(c.locale, isNull);

    await c.setThemeMode(ThemeMode.dark);
    await c.setLanguage('ru');

    final again = SettingsController(PrefsSettingsStore());
    await again.load();
    expect(again.themeMode, ThemeMode.dark);
    expect(again.locale, const Locale('ru'));

    await again.setLanguage(null);
    final third = SettingsController(PrefsSettingsStore());
    await third.load();
    expect(third.locale, isNull);
  });
}
