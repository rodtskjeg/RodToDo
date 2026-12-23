import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/domain/organise.dart';
import 'package:to_do_app/domain/quick_parse.dart';
import 'package:to_do_app/domain/repeat.dart';
import 'package:to_do_app/domain/task.dart';

void main() {
  // A Wednesday, 9:30.
  final now = DateTime(2026, 12, 23, 9, 30);
  const lists = [
    TaskList(id: 1, name: 'Work', sortOrder: 0),
    TaskList(id: 2, name: 'Work trip', sortOrder: 1),
  ];

  QuickParse parse(String text, [String language = 'en']) => parseQuickAdd(
    text,
    now: now,
    language: language,
    lists: lists,
    labels: const [Label(id: 1, name: 'at home')],
  );
  DateTime d(int month, int day, [int year = 2026]) =>
      DateTime(year, month, day);

  void check(
    String language,
    Map<String, (String, DateTime?, int?, String?)> cases,
  ) {
    cases.forEach((text, want) {
      test('[$language] $text', () {
        final p = parse(text, language);
        expect((p.title, p.dueDate, p.dueTime, p.repeat?.encode()), want);
      });
    });
  }

  check('en', {
    'Call Anna tomorrow at 9': ('Call Anna', d(12, 24), 540, null),
    'Call Anna at 9 tomorrow': ('Call Anna', d(12, 24), 540, null),
    'Report 2:15pm today': ('Report', d(12, 23), 855, null),
    'Lunch 12am today': ('Lunch', d(12, 23), 0, null),
    'Gym at 8am': ('Gym', d(12, 24), 480, null),
    'Gym at 18:00': ('Gym', d(12, 23), 1080, null),
    'Pay rent on 8 Jan': ('Pay rent', d(1, 8, 2027), null, null),
    'Pay rent Jan 8th, 2028': ('Pay rent', d(1, 8, 2028), null, null),
    'Meet on wed': ('Meet', d(12, 30), null, null),
    'Meet Friday': ('Meet', d(12, 25), null, null),
    'Check in 2 weeks': ('Check', d(1, 6, 2027), null, null),
    'Trip in 2 months': ('Trip', d(2, 23, 2027), null, null),
    'Pills every day at 8:00': ('Pills', d(12, 23), 480, '1d'),
    'Water plants every 3 days': ('Water plants', d(12, 23), null, '3d'),
    'Gym every mon and thu': ('Gym', d(12, 24), null, '1w:1,4'),
    'Standup every weekday': ('Standup', d(12, 23), null, '1w:1,2,3,4,5'),
    'Rent every month 31 Dec': ('Rent', d(12, 31), null, '1m@31'),
    'Backup weekly': ('Backup', d(12, 23), null, '1w'),
    'Fly 2027-03-01': ('Fly', d(3, 1, 2027), null, null),
    // Must stay plain text.
    'Buy sun cream': ('Buy sun cream', null, null, null),
    'Write daily report': ('Write daily report', null, null, null),
    'Dinner at 5 Main Street': ('Dinner at 5 Main Street', null, null, null),
    'Read chapter 3': ('Read chapter 3', null, null, null),
    'Party 31 Feb': ('Party 31 Feb', null, null, null),
    'Meet at 25:00': ('Meet at 25:00', null, null, null),
    'Todayish thing': ('Todayish thing', null, null, null),
    'tomorrow': ('tomorrow', null, null, null),
  });

  check('de', {
    'Anna anrufen morgen um 9': ('Anna anrufen', d(12, 24), 540, null),
    'Arzt übermorgen 14:30 Uhr': ('Arzt', d(12, 25), 870, null),
    'Miete am 8. Januar': ('Miete', d(1, 8, 2027), null, null),
    'Miete 8.1.': ('Miete', d(1, 8, 2027), null, null),
    'Sport jeden Mo und Do': ('Sport', d(12, 24), null, '1w:1,4'),
    'Blumen alle 3 Tage': ('Blumen', d(12, 23), null, '3d'),
    'Müll am Freitag': ('Müll', d(12, 25), null, null),
    'Prüfen in 2 Wochen': ('Prüfen', d(1, 6, 2027), null, null),
    'Call Anna tomorrow': ('Call Anna', d(12, 24), null, null),
    'So schnell wie möglich': ('So schnell wie möglich', null, null, null),
    'Vormorgen lesen': ('Vormorgen lesen', null, null, null),
  });

  check('ru', {
    'Позвонить Анне завтра в 9': ('Позвонить Анне', d(12, 24), 540, null),
    'Врач послезавтра в 14:30': ('Врач', d(12, 25), 870, null),
    'Оплатить 8 января': ('Оплатить', d(1, 8, 2027), null, null),
    'Спорт каждый понедельник': ('Спорт', d(12, 28), null, '1w:1'),
    'Цветы каждые 3 дня': ('Цветы', d(12, 23), null, '3d'),
    'Отчёт по будням': ('Отчёт', d(12, 23), null, '1w:1,2,3,4,5'),
    'Мусор в пятницу': ('Мусор', d(12, 25), null, null),
    'Проверить через 2 недели': ('Проверить', d(1, 6, 2027), null, null),
    'Прочитать главу 3': ('Прочитать главу 3', null, null, null),
  });

  test('list, labels, priority, deadline and length', () {
    final p = parse(
      'Book hotel #work trip @phone @at home !high {8 Jan} '
      'tomorrow at 9 for 30 min',
    );
    expect(p.title, 'Book hotel');
    expect(p.listId, 2);
    expect(p.labels, ['at home', 'phone']);
    expect(p.priority, Priority.high);
    expect(p.deadline, d(1, 8, 2027));
    expect((p.dueDate, p.dueTime, p.duration), (d(12, 24), 540, 30));
  });

  test('unknown lists, mail addresses and lone lengths stay text', () {
    for (final text in [
      'Fix issue #42',
      'Write to anna@example.com',
      'Rest for 30 min',
      'Use {braces}',
      'Wow!',
    ]) {
      final p = parse(text);
      expect(p.title, text);
      expect(p.ranges, isEmpty, reason: text);
    }
  });

  test('ranges point at the recognised words', () {
    const text = 'Call tomorrow at 9 !low';
    expect(
      [for (final (a, b) in parse(text).ranges) text.substring(a, b)],
      ['tomorrow', 'at 9', '!low'],
    );
  });

  test('every other rule survives storage', () {
    final r = parse('Clean every 2 weeks').repeat!;
    expect(r, const Repeat(every: 2, unit: RepeatUnit.week));
  });
}
