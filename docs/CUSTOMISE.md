# Make it your own

The code is MIT licensed: copy it, rename it, change it. Start here.

## Name, colours, features

Edit the defaults in [`lib/app_config.dart`](../lib/app_config.dart):

| Setting | What it changes |
|---|---|
| `name` | The name shown inside the app |
| `lightAccent`, `darkAccent` | Buttons, selected chips, check marks and links |
| `labels`, `sections`, `subtasks` | `false` hides the buttons that create them. Existing data stays |
| `reminders` | `false` turns notifications off |
| `smartInput` | `false` stops quick add from reading dates in the text |

Text on accent buttons turns white or dark by itself. Links use the accent on the background, so choose a colour with at least 4.5:1 contrast. `fvm flutter test` checks this for you.

## Name and icon on the phone

| What | Where |
|---|---|
| Name under the icon, Android | `android:label` in `android/app/src/main/AndroidManifest.xml` |
| Name under the icon, iOS | `CFBundleDisplayName` and `CFBundleName` in `ios/Runner/Info.plist` |
| App id, Android | `namespace` and `applicationId` in `android/app/build.gradle.kts`, and the Kotlin package folder |
| App id, iOS | Bundle Identifier in Xcode (Runner target) |
| Icon | `android/app/src/main/res/mipmap-*` and `ios/Runner/Assets.xcassets/AppIcon.appiconset` |

Change the app id before your first release: two apps with the same id cannot be installed side by side.

## Everything else

| What | Where |
|---|---|
| All other colours, spacing, corners, list colours | `lib/ui/theme/rod_colors.dart` |
| Text styles and buttons | `lib/ui/theme/app_theme.dart` |
| Texts and languages | `lib/l10n/app_*.arb`, then `fvm flutter gen-l10n`. For a new language, copy `app_en.arb` |
| Words that quick add understands | `lib/domain/quick_parse.dart`: add an entry to `_languages` |
| Notification icon, Android | `android/app/src/main/res/drawable/ic_notification.xml` (white on transparent) |
| Sample tasks | `lib/data/demo_data.dart` |
| Database tables | `lib/data/db/app_database.dart`. Raise `schemaVersion` and add an upgrade step when you change them |

Leave `"app": "RodToDo"` in `lib/data/task_json.dart` unless you want to reject existing export files.
