import 'dart:io';

import 'package:path/path.dart' as p;

/// Attachments and automatic backups in the app's own folder.
class AppFiles {
  /// [root] is the folder to use, usually the app's documents folder.
  AppFiles(this._root);

  final Future<Directory> Function() _root;
  static const _keep = 7;

  Future<Directory> _folder(String name) async =>
      Directory(p.join((await _root()).path, name)).create(recursive: true);

  // ---- attachments -------------------------------------------------------

  /// Copies the file at [path] into the app and returns its new name.
  Future<String> attach(String path) async {
    final folder = await _folder('attachments');
    final name =
        '${DateTime.now().microsecondsSinceEpoch}'
        '${p.extension(path).toLowerCase()}';
    await File(path).copy(p.join(folder.path, name));
    return name;
  }

  /// The attachment [name], or null when it is not on this phone.
  Future<File?> attachment(String name) async {
    // Names can come from an imported file: never leave the folder.
    if (p.basename(name) != name) return null;
    final file = File(p.join((await _folder('attachments')).path, name));
    return await file.exists() ? file : null;
  }

  /// Deletes attachments that neither [used] nor a backup mentions.
  Future<void> cleanUp(Set<String> used) async {
    final saved = [
      for (final b in await backups()) await b.readAsString(),
    ].join();
    await for (final f in (await _folder('attachments')).list()) {
      final name = p.basename(f.path);
      if (f is File && !used.contains(name) && !saved.contains(name)) {
        await f.delete();
      }
    }
  }

  // ---- backups -----------------------------------------------------------

  /// Newest first.
  Future<List<File>> backups() async {
    final all = [
      await for (final f in (await _folder('backups')).list())
        if (f is File && p.extension(f.path) == '.json') f,
    ];
    return all..sort((a, b) => b.path.compareTo(a.path));
  }

  /// When [backup] was made, from its name.
  static DateTime? timeOf(File backup) =>
      DateTime.tryParse(p.basenameWithoutExtension(backup.path));

  /// Writes a backup and keeps the newest seven.
  Future<void> backUp(String json, DateTime now) async {
    String two(int n) => '$n'.padLeft(2, '0');
    final name =
        '${now.year}${two(now.month)}${two(now.day)}'
        'T${two(now.hour)}${two(now.minute)}${two(now.second)}.json';
    final folder = await _folder('backups');
    // Rename, so a crash never leaves half a backup.
    final draft = File(p.join(folder.path, '$name.tmp'));
    await draft.writeAsString(json, flush: true);
    await draft.rename(p.join(folder.path, name));
    for (final old in (await backups()).skip(_keep)) {
      await old.delete();
    }
  }

  /// Whether there is already a backup from the day of [now].
  Future<bool> hasBackupOf(DateTime now) async {
    final newest = (await backups()).firstOrNull;
    final at = newest == null ? null : timeOf(newest);
    return at != null &&
        (at.year, at.month, at.day) == (now.year, now.month, now.day);
  }
}
