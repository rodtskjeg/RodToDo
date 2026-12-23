import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_config.dart';
import '../../data/app_files.dart';
import '../../data/settings_store.dart' show SwipeAction;
import '../../l10n/app_localizations.dart';
import '../tasks/task_actions.dart' show swipeName;
import '../tasks/task_list_view_model.dart';
import '../theme/accents.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/glow_backdrop.dart';
import '../widgets/options_sheet.dart';
import 'settings_controller.dart';

/// Language names stay in their own language, so anyone can find theirs.
const _languages = {'en': 'English', 'de': 'Deutsch', 'ru': 'Русский'};

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _version;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform()
        .then((info) {
          if (mounted) setState(() => _version = info.version);
        })
        .catchError((Object _) {});
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _pickTheme() async {
    final l = AppLocalizations.of(context);
    final s = context.read<SettingsController>();
    final choice = await showOptionsSheet<ThemeMode>(
      context,
      title: l.themeLabel,
      selected: s.themeMode,
      options: [
        Option(
          ThemeMode.system,
          l.themeSystem,
          icon: Icons.brightness_auto_outlined,
        ),
        Option(ThemeMode.light, l.themeLight, icon: Icons.light_mode_outlined),
        Option(ThemeMode.dark, l.themeDark, icon: Icons.dark_mode_outlined),
      ],
    );
    if (choice != null) await s.setThemeMode(choice.value);
  }

  Future<void> _pickLanguage() async {
    final l = AppLocalizations.of(context);
    final s = context.read<SettingsController>();
    final choice = await showOptionsSheet<String>(
      context,
      title: l.languageLabel,
      selected: s.languageCode ?? '',
      options: [
        Option('', l.languageSystem),
        for (final e in _languages.entries) Option(e.key, e.value),
      ],
    );
    if (choice != null) {
      await s.setLanguage(choice.value.isEmpty ? null : choice.value);
    }
  }

  Future<void> _pickAccent() async {
    final l = AppLocalizations.of(context);
    final s = context.read<SettingsController>();
    final light = Theme.of(context).brightness == Brightness.light;
    final config = context.config;
    final choice = await showOptionsSheet<String>(
      context,
      title: l.accentLabel,
      selected: s.accent ?? '',
      options: [
        Option(
          '',
          l.accentDefault,
          dot: light ? config.lightAccent : config.darkAccent,
        ),
        for (final MapEntry(key: name, value: (inLight, inDark))
            in accents.entries)
          Option(name, accentName(l, name), dot: light ? inLight : inDark),
      ],
    );
    if (choice != null) {
      await s.setAccent(choice.value.isEmpty ? null : choice.value);
    }
  }

  Future<void> _pickSwipe({required bool right}) async {
    final l = AppLocalizations.of(context);
    final s = context.read<SettingsController>();
    final choice = await showOptionsSheet<SwipeAction>(
      context,
      title: right ? l.swipeRightLabel : l.swipeLeftLabel,
      selected: right ? s.swipeRight : s.swipeLeft,
      options: [for (final a in SwipeAction.values) Option(a, swipeName(l, a))],
    );
    if (choice == null) return;
    await (right
        ? s.setSwipes(right: choice.value)
        : s.setSwipes(left: choice.value));
  }

  Future<void> _restore(AppFiles files) async {
    final l = AppLocalizations.of(context);
    final vm = context.read<TaskListViewModel>();
    final format = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    final all = await files.backups();
    if (!mounted) return;
    if (all.isEmpty) return _snack(l.noBackups);
    final choice = await showOptionsSheet<File>(
      context,
      title: l.backupsLabel,
      options: [
        for (final f in all)
          if (AppFiles.timeOf(f) case final at?)
            Option(f, format.format(at), icon: Icons.history_rounded),
      ],
    );
    if (choice == null) return;
    final json = await choice.value.readAsString();
    if (mounted) await confirmAndImport(context, vm, json);
  }

  Future<void> _export(Rect origin) async {
    final l = AppLocalizations.of(context);
    final app = context.config.name;
    final json = context.read<TaskListViewModel>().exportJson();
    final dir = await getTemporaryDirectory();
    final now = DateTime.now();
    final name =
        'rodtodo-tasks-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.json';
    final file = File(p.join(dir.path, name));
    await file.writeAsString(json);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: l.exportSubject(app),
        sharePositionOrigin: origin,
      ),
    );
  }

  Future<void> _import() async {
    final l = AppLocalizations.of(context);
    final app = context.config.name;
    final vm = context.read<TaskListViewModel>();
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty || !mounted) return;
    final String text;
    try {
      text = utf8.decode(await files.single.readAsBytes());
    } catch (_) {
      _snack(l.importFailed(app));
      return;
    }
    if (!mounted) return;
    await confirmAndImport(context, vm, text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    final s = context.watch<SettingsController>();
    final padding = MediaQuery.paddingOf(context);
    final themeLabel = switch (s.themeMode) {
      ThemeMode.system => l.themeSystem,
      ThemeMode.light => l.themeLight,
      ThemeMode.dark => l.themeDark,
    };

    Widget section(String title, List<Widget> rows) => Padding(
      padding: const EdgeInsets.only(bottom: RodSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, RodSpace.sm),
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                style: context.text.labelSmall!.copyWith(
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
          RowGroup(children: rows),
        ],
      ),
    );

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: GlowBackdrop()),
          ListView(
            padding: EdgeInsets.fromLTRB(
              18,
              padding.top + 8 + 60 + 20,
              18,
              padding.bottom + 24,
            ),
            children: [
              section(l.appearanceSection, [
                ValueRow(
                  icon: Icons.dark_mode_outlined,
                  label: l.themeLabel,
                  value: themeLabel,
                  onTap: _pickTheme,
                ),
                ValueRow(
                  icon: Icons.palette_outlined,
                  label: l.accentLabel,
                  value: accentName(l, s.accent),
                  onTap: _pickAccent,
                ),
                ValueRow(
                  icon: Icons.language_rounded,
                  label: l.languageLabel,
                  value: _languages[s.languageCode] ?? l.languageSystem,
                  onTap: _pickLanguage,
                ),
              ]),
              section(l.swipesSection, [
                ValueRow(
                  icon: Icons.swipe_right_outlined,
                  label: l.swipeRightLabel,
                  value: swipeName(l, s.swipeRight),
                  onTap: () => _pickSwipe(right: true),
                ),
                ValueRow(
                  icon: Icons.swipe_left_outlined,
                  label: l.swipeLeftLabel,
                  value: swipeName(l, s.swipeLeft),
                  onTap: () => _pickSwipe(right: false),
                ),
              ]),
              if (context.config.reminders)
                section(l.remindersLabel, [
                  MergeSemantics(
                    child: ValueRow(
                      icon: Icons.notifications_outlined,
                      label: l.autoReminder,
                      onTap: () => s.setAutoReminder(!s.autoReminder),
                      trailing: Switch(
                        value: s.autoReminder,
                        onChanged: s.setAutoReminder,
                      ),
                    ),
                  ),
                ]),
              section(l.dataSection, [
                Builder(
                  builder: (rowContext) => ValueRow(
                    icon: Icons.ios_share_rounded,
                    label: l.exportLabel,
                    value: l.jsonFile,
                    onTap: () {
                      final box = rowContext.findRenderObject() as RenderBox?;
                      final origin = box == null
                          ? Rect.zero
                          : box.localToGlobal(Offset.zero) & box.size;
                      _export(origin);
                    },
                  ),
                ),
                ValueRow(
                  icon: Icons.download_rounded,
                  label: l.importLabel,
                  value: l.jsonFile,
                  onTap: _import,
                ),
                if (context.read<AppFiles?>() case final files?)
                  ValueRow(
                    icon: Icons.history_rounded,
                    label: l.backupsLabel,
                    value: l.backupsDaily,
                    onTap: () => _restore(files),
                  ),
              ]),
              section(l.aboutSection, [
                ValueRow(
                  icon: Icons.info_outline_rounded,
                  label: l.versionLabel,
                  value: _version ?? '…',
                ),
                ValueRow(
                  icon: Icons.description_outlined,
                  label: l.licensesLabel,
                  value: 'MIT',
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: context.config.name,
                    applicationVersion: _version,
                  ),
                ),
              ]),
              Text(
                l.privacyNote(context.config.name),
                textAlign: TextAlign.center,
                style: context.text.bodySmall!.copyWith(color: c.textSecondary),
              ),
            ],
          ),
          Positioned(
            left: 18,
            right: 18,
            top: padding.top + 8,
            child: DetailBar(title: l.settingsTitle),
          ),
        ],
      ),
    );
  }
}

/// Null is the app's own colour.
String accentName(AppLocalizations l, String? name) => switch (name) {
  'violet' => l.colourViolet,
  'rose' => l.colourRose,
  'amber' => l.colourAmber,
  'teal' => l.colourTeal,
  'slate' => l.colourSlate,
  _ => l.accentDefault,
};

/// Parses [json], asks before replacing the current tasks, then imports.
/// Separate from the file picker so it can be tested.
Future<void> confirmAndImport(
  BuildContext context,
  TaskListViewModel vm,
  String json,
) async {
  final l = AppLocalizations.of(context);
  final app = context.config.name;
  final files = context.read<AppFiles?>();
  final messenger = ScaffoldMessenger.of(context);
  void snack(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  final List<dynamic> parsed;
  try {
    parsed = (jsonDecode(json) as Map)['tasks'] as List;
  } catch (_) {
    snack(l.importFailed(app));
    return;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.importConfirmTitle),
      content: Text(l.importConfirmBody(vm.tasks.length, parsed.length)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.replace),
        ),
      ],
    ),
  );
  if (ok != true) return;
  try {
    // A way back if this was the wrong file.
    await files?.backUp(vm.exportJson(), vm.now);
  } catch (_) {
    snack(l.backupFailed);
    return;
  }
  try {
    if (await vm.importJson(json)) snack(l.importDone(vm.tasks.length));
  } on FormatException {
    snack(l.importFailed(app));
  }
}
