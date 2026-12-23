import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:to_do_app/data/app_files.dart';

void main() {
  late Directory dir;
  late AppFiles files;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('rodtodo');
    files = AppFiles(() async => dir);
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  test('keeps the newest seven backups', () async {
    for (var d = 1; d <= 9; d++) {
      await files.backUp('{"day":$d}', DateTime(2026, 12, d, 8));
    }
    final all = await files.backups();
    expect(all, hasLength(7));
    expect(AppFiles.timeOf(all.first), DateTime(2026, 12, 9, 8));
    expect(await all.last.readAsString(), '{"day":3}');
    expect(await files.hasBackupOf(DateTime(2026, 12, 9, 23)), isTrue);
    expect(await files.hasBackupOf(DateTime(2026, 12, 10)), isFalse);
  });

  test('copies attachments and cleans up unused ones', () async {
    final source = File(p.join(dir.path, 'Plan.PDF'))..writeAsStringSync('x');
    final used = await files.attach(source.path);
    final inBackup = await files.attach(source.path);
    final unused = await files.attach(source.path);
    expect(used, endsWith('.pdf'));
    await files.backUp('{"file":"$inBackup"}', DateTime(2026));
    await files.cleanUp({used});
    expect(await files.attachment(used), isNotNull);
    expect(await files.attachment(inBackup), isNotNull);
    expect(await files.attachment(unused), isNull);
    expect(source.existsSync(), isTrue);
  });

  test('a name from an import cannot leave the folder', () async {
    File(p.join(dir.path, 'secret.txt')).writeAsStringSync('x');
    expect(await files.attachment('../secret.txt'), isNull);
  });
}
