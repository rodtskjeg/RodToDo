import 'package:flutter/foundation.dart';

import 'organise.dart';
import 'repeat.dart';
import 'task.dart';

/// What was recognised in a typed task, such as
/// `Call Anna tomorrow at 9 #Work @phone !high`.
@immutable
class QuickParse {
  const QuickParse({
    required this.title,
    this.dueDate,
    this.dueTime,
    this.duration,
    this.deadline,
    this.repeat,
    this.priority,
    this.listId,
    this.labels = const [],
    this.ranges = const [],
    this.dateTyped = false,
  });

  /// The text without the recognised parts.
  final String title;
  final DateTime? dueDate, deadline;
  final int? dueTime, duration;
  final Repeat? repeat;
  final Priority? priority;
  final int? listId;

  /// Label names as typed; they may not exist yet.
  final List<String> labels;

  /// False when [dueDate] only follows from a time or a repeat.
  final bool dateTyped;

  /// Recognised parts of the text as (start, end), for highlighting.
  final List<(int, int)> ranges;
}

/// Reads dates, times and markers from [text]. English always works; German
/// and Russian when [language] is `de` or `ru`.
///
/// To add a language, add a [_Words] entry to [_languages].
QuickParse parseQuickAdd(
  String text, {
  required DateTime now,
  required String language,
  List<TaskList> lists = const [],
  List<Label> labels = const [],
}) =>
    _Parser(text, now, [?_languages[language], _english], lists, labels).run();

const _before = r'(?<![\p{L}\p{N}])', _after = r'(?![\p{L}\p{N}])';

/// Nothing but recognised parts may follow; those are blanked out first.
const _atEnd = r'(?=\s*$)';

RegExp _re(String body, {String end = _after}) =>
    RegExp('$_before(?:$body)$end', caseSensitive: false, unicode: true);

class _Words {
  const _Words({
    required this.days,
    required this.weekdays,
    required this.shortWeekdays,
    required this.onDay,
    required this.months,
    required this.inUnits,
    required this.units,
    required this.nextWeek,
    required this.nextMonth,
    required this.every,
    required this.everyUnit,
    required this.workdays,
    required this.and,
    required this.times,
    required this.length,
  });

  /// Pattern to days from today; longer phrases first.
  final Map<String, int> days;

  /// Seven patterns from Monday. Short ones only count after [onDay] or
  /// [every], because words like "sun" or "so" mean other things too.
  final List<String> weekdays, shortWeekdays;
  final String onDay;

  /// Twelve patterns from January.
  final List<String> months;

  /// Pattern before a number, as in "in 3 weeks".
  final String inUnits;
  final Map<String, RepeatUnit> units;
  final String nextWeek, nextMonth;

  /// Pattern before a unit or weekday, as in "every".
  final String every;

  /// Whole phrases such as "daily", matched at the end only.
  final Map<String, RepeatUnit> everyUnit;
  final String workdays, and;

  /// Patterns with the groups `h`, optional `m` and optional `p` (am or pm).
  /// `true` means it only counts at the end of the text.
  final Map<String, bool> times;

  /// Pattern with the groups `n` and either `min` or `hour`.
  final String length;
}

const _english = _Words(
  days: {'day after tomorrow': 2, 'tomorrow|tmrw?': 1, 'today': 0},
  weekdays: [
    'mondays?',
    'tuesdays?',
    'wednesdays?',
    'thursdays?',
    'fridays?',
    'saturdays?',
    'sundays?',
  ],
  shortWeekdays: ['mon', 'tues?', 'wed', 'thu(?:rs?)?', 'fri', 'sat', 'sun'],
  onDay: 'on|next|this|by',
  months: [
    'jan(?:uary)?',
    'feb(?:ruary)?',
    'mar(?:ch)?',
    'apr(?:il)?',
    'may',
    'june?',
    'july?',
    'aug(?:ust)?',
    'sept?(?:ember)?',
    'oct(?:ober)?',
    'nov(?:ember)?',
    'dec(?:ember)?',
  ],
  inUnits: 'in',
  units: {
    'days?': RepeatUnit.day,
    'weeks?': RepeatUnit.week,
    'months?': RepeatUnit.month,
    'years?': RepeatUnit.year,
  },
  nextWeek: 'next week',
  nextMonth: 'next month',
  every: 'every',
  everyUnit: {
    'daily': RepeatUnit.day,
    'weekly': RepeatUnit.week,
    'monthly': RepeatUnit.month,
    'yearly': RepeatUnit.year,
  },
  workdays: 'every (?:weekday|workday)',
  and: 'and',
  times: {
    r'(?:at )?(?<h>\d{1,2})(?::(?<m>\d{2}))? ?(?<p>am|pm)': false,
    r'(?:at )?(?<h>\d{1,2}):(?<m>\d{2})': false,
    r'at (?<h>\d{1,2})': true,
  },
  length: r'for (?<n>\d{1,3}) ?(?:(?<min>min(?:ute)?s?)|(?<hour>h|hours?))',
);

const _languages = {
  'de': _Words(
    days: {'übermorgen': 2, 'morgen': 1, 'heute': 0},
    weekdays: [
      'montags?',
      'dienstags?',
      'mittwochs?',
      'donnerstags?',
      'freitags?',
      'samstags?|sonnabends?',
      'sonntags?',
    ],
    shortWeekdays: ['mo', 'di', 'mi', 'do', 'fr', 'sa', 'so'],
    onDay: 'am|nächsten|diesen|bis',
    months: [
      'jan(?:uar)?',
      'feb(?:ruar)?',
      'märz|mär',
      'apr(?:il)?',
      'mai',
      'juni?',
      'juli?',
      'aug(?:ust)?',
      'sept?(?:ember)?',
      'okt(?:ober)?',
      'nov(?:ember)?',
      'dez(?:ember)?',
    ],
    inUnits: 'in',
    units: {
      'tag(?:e|en)?': RepeatUnit.day,
      'wochen?': RepeatUnit.week,
      'monat(?:e|en)?': RepeatUnit.month,
      'jahr(?:e|en)?': RepeatUnit.year,
    },
    nextWeek: 'nächste woche',
    nextMonth: 'nächsten monat',
    every: 'jeden|jede|jedes|alle',
    everyUnit: {
      'täglich': RepeatUnit.day,
      'wöchentlich': RepeatUnit.week,
      'monatlich': RepeatUnit.month,
      'jährlich': RepeatUnit.year,
    },
    workdays: 'werktags|jeden werktag',
    and: 'und',
    times: {
      r'(?:um )?(?<h>\d{1,2})(?::(?<m>\d{2}))? uhr': false,
      r'(?:um )?(?<h>\d{1,2}):(?<m>\d{2})': false,
      r'um (?<h>\d{1,2})': true,
    },
    length:
        r'für (?<n>\d{1,3}) ?(?:(?<min>min(?:uten?)?)|(?<hour>std|stunden?))',
  ),
  'ru': _Words(
    days: {'послезавтра': 2, 'завтра': 1, 'сегодня': 0},
    weekdays: [
      'понедельник(?:ам)?',
      'вторник(?:ам)?',
      'сред(?:а|у|ам)',
      'четверг(?:ам)?',
      'пятниц(?:а|у|ам)',
      'суббот(?:а|у|ам)',
      'воскресень(?:е|ям)',
    ],
    shortWeekdays: ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'],
    onDay: 'во?',
    months: [
      'янв(?:аря)?',
      'фев(?:раля)?',
      'мар(?:та)?',
      'апр(?:еля)?',
      'мая',
      'июня?',
      'июля?',
      'авг(?:уста)?',
      'сен(?:т|тября)?',
      'окт(?:ября)?',
      'ноя(?:бря)?',
      'дек(?:абря)?',
    ],
    inUnits: 'через',
    units: {
      'дней|дня|день': RepeatUnit.day,
      'недель|недели|неделю': RepeatUnit.week,
      'месяцев|месяца|месяц': RepeatUnit.month,
      'лет|года|год': RepeatUnit.year,
    },
    nextWeek: 'на следующей неделе',
    nextMonth: 'в следующем месяце',
    every: 'кажд(?:ый|ую|ое|ые)|по',
    everyUnit: {
      'ежедневно': RepeatUnit.day,
      'еженедельно': RepeatUnit.week,
      'ежемесячно': RepeatUnit.month,
      'ежегодно': RepeatUnit.year,
    },
    workdays: 'по будням|каждый будний день',
    and: 'и',
    times: {
      r'(?:в )?(?<h>\d{1,2}):(?<m>\d{2})': false,
      r'в (?<h>\d{1,2})(?: час(?:а|ов)?)?': true,
    },
    length:
        r'на (?<n>\d{1,3}) ?(?:(?<min>мин(?:ут[уы]?)?)|(?<hour>ч|час(?:а|ов)?))',
  ),
};

class _Parser {
  _Parser(this.text, this.now, this.words, this.lists, this.labels)
    : rest = text;

  final String text;
  final DateTime now;
  final List<_Words> words;
  final List<TaskList> lists;
  final List<Label> labels;

  /// [text] with recognised parts replaced by spaces, so positions match.
  String rest;
  final ranges = <(int, int)>[];

  DateTime get today => DateTime(now.year, now.month, now.day);

  void take(int start, int end) {
    ranges.add((start, end));
    rest = rest.replaceRange(start, end, ' ' * (end - start));
  }

  /// First match of [re] that [read] accepts.
  T? find<T>(RegExp re, T? Function(RegExpMatch m) read) {
    for (final m in re.allMatches(rest)) {
      final value = read(m);
      if (value != null) {
        take(m.start, m.end);
        return value;
      }
    }
    return null;
  }

  T? first<T>(Iterable<T? Function()> tries) {
    for (final attempt in tries) {
      final value = attempt();
      if (value != null) return value;
    }
    return null;
  }

  QuickParse run() {
    final deadline = _deadline();
    final listId = _list();
    final labelNames = _labels();
    final priority = _priority();
    final repeat = first([for (final w in words) () => _repeat(w)]);
    final date = first([for (final w in words) () => _date(w), _numericDate]);
    // The length goes first, so "at 9 for 30 min" ends with the time. It
    // means nothing without one, so put it back if there is none.
    final before = (rest, ranges.length);
    var duration = first([for (final w in words) () => _length(w)]);
    int? readTime() => first([for (final w in words) () => _time(w)]);
    var time = readTime();
    if (time == null && duration != null) {
      duration = null;
      rest = before.$1;
      ranges.removeRange(before.$2, ranges.length);
      time = readTime();
    }
    return _finish(
      deadline,
      listId,
      labelNames,
      priority,
      repeat,
      date,
      time,
      duration,
    );
  }

  QuickParse _finish(
    DateTime? deadline,
    int? listId,
    List<String> labelNames,
    Priority? priority,
    Repeat? repeat,
    DateTime? date,
    int? time,
    int? duration,
  ) {
    var due = date;
    if (due == null && repeat != null) due = repeat.firstFrom(today);
    if (due == null && time != null) {
      // A time alone means its next occurrence.
      final passed = time <= now.hour * 60 + now.minute;
      due = passed ? _plus(1) : today;
    }
    final title = rest
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[\s,;]+|[\s,;]+$'), '');
    // Only markers, no text left: take everything as the title.
    if (title.isEmpty) return QuickParse(title: text.trim());
    ranges.sort((a, b) => a.$1.compareTo(b.$1));
    return QuickParse(
      title: title,
      dueDate: due,
      dueTime: time,
      duration: duration,
      deadline: deadline,
      repeat: due == null ? null : repeat?.startingOn(due),
      priority: priority,
      listId: listId,
      labels: labelNames,
      ranges: ranges,
      dateTyped: date != null,
    );
  }

  // ---- markers -----------------------------------------------------------

  DateTime? _deadline() => find(RegExp(r'\{([^{}]+)\}'), (m) {
    final inner = _Parser(m[1]!, now, words, const [], const []);
    final date = inner.first([
      for (final w in words) () => inner._date(w),
      inner._numericDate,
    ]);
    return inner.rest.trim().isEmpty ? date : null;
  });

  /// [names] after [sign], longest first so "Work trip" beats "Work".
  RegExp _named(String sign, Iterable<String> names) {
    final sorted = names.map(RegExp.escape).toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    return RegExp(
      '(?<!\\S)$sign(${sorted.join('|')})$_after',
      caseSensitive: false,
      unicode: true,
    );
  }

  int? _list() => lists.isEmpty
      ? null
      : find(
          _named('#', lists.map((l) => l.name)),
          (m) => lists
              .firstWhere((l) => l.name.toLowerCase() == m[1]!.toLowerCase())
              .id,
        );

  List<String> _labels() {
    final out = <String>[];
    for (final re in [
      if (labels.isNotEmpty) _named('@', labels.map((l) => l.name)),
      RegExp(r'(?<!\S)@([\p{L}\p{N}_-]{1,60})(?!\S)', unicode: true),
    ]) {
      String? name;
      while ((name = find(re, (m) => m[1])) != null) {
        if (!out.any((x) => x.toLowerCase() == name!.toLowerCase())) {
          out.add(name!);
        }
      }
    }
    return out;
  }

  Priority? _priority() => find(
    RegExp(
      r'(?<!\S)!(1|2|3|high|medium|low|hoch|mittel|niedrig|'
      r'высокий|средний|низкий)(?!\S)',
      caseSensitive: false,
      unicode: true,
    ),
    (m) => switch (m[1]!.toLowerCase()) {
      '1' || 'high' || 'hoch' || 'высокий' => Priority.high,
      '2' || 'medium' || 'mittel' || 'средний' => Priority.medium,
      _ => Priority.low,
    },
  );

  // ---- repeats -----------------------------------------------------------

  Repeat? _repeat(_Words w) => first([
    () => find(_re(w.workdays), (_) => Repeat.workdays),
    () {
      final day = [
        ...w.weekdays,
        ...w.shortWeekdays,
      ].map((p) => '(?:$p)').join('|');
      return find(
        _re('(?:${w.every}) ((?:$day)(?:(?:, ?| ${w.and} )(?:$day))*)'),
        (m) => Repeat(
          unit: RepeatUnit.week,
          weekdays: {
            for (var i = 0; i < 7; i++)
              if (_re('${w.weekdays[i]}|${w.shortWeekdays[i]}').hasMatch(m[1]!))
                i + 1,
          },
        ),
      );
    },
    for (final MapEntry(key: pattern, value: unit) in w.units.entries)
      () => find(_re('(?:${w.every}) (?:(\\d{1,2}) )?(?:$pattern)'), (m) {
        final n = int.parse(m[1] ?? '1');
        return n == 0 ? null : Repeat(every: n, unit: unit);
      }),
    for (final MapEntry(key: pattern, value: unit) in w.everyUnit.entries)
      () => find(_re(pattern, end: _atEnd), (_) => Repeat(unit: unit)),
  ]);

  // ---- dates -------------------------------------------------------------

  DateTime _plus(int days) =>
      DateTime(today.year, today.month, today.day + days);

  DateTime _plusMonths(int months) {
    final last = DateTime(today.year, today.month + months + 1, 0);
    return DateTime(
      last.year,
      last.month,
      today.day < last.day ? today.day : last.day,
    );
  }

  /// Null for days that do not exist. Without a year: the next such day.
  DateTime? _calendar(int day, int month, int? year) {
    DateTime? valid(int y) {
      final d = DateTime(y, month, day);
      return d.month == month && d.day == day ? d : null;
    }

    if (month < 1 || month > 12 || day < 1) return null;
    if (year != null) return valid(year < 100 ? 2000 + year : year);
    final d = valid(today.year);
    return d == null || d.isBefore(today) ? valid(today.year + 1) : d;
  }

  DateTime? _date(_Words w) => first([
    for (final MapEntry(key: pattern, value: days) in w.days.entries)
      () => find(_re(pattern), (_) => _plus(days)),
    () => find(_re(w.nextWeek), (_) => _plus(7)),
    () => find(_re(w.nextMonth), (_) => _plusMonths(1)),
    for (final MapEntry(key: pattern, value: unit) in w.units.entries)
      () => find(_re('(?:${w.inUnits}) (\\d{1,3}) (?:$pattern)'), (m) {
        final n = int.parse(m[1]!);
        return switch (unit) {
          RepeatUnit.day => _plus(n),
          RepeatUnit.week => _plus(n * 7),
          RepeatUnit.month => _plusMonths(n),
          RepeatUnit.year => _plusMonths(n * 12),
        };
      }),
    for (var i = 0; i < 12; i++) ...[
      () => find(
        _re(
          '(?:(?:${w.onDay}) )?(\\d{1,2})(?:st|nd|rd|th|\\.)? '
          '(?:${w.months[i]})\\.?(?: (\\d{4}))?',
        ),
        (m) => _calendar(
          int.parse(m[1]!),
          i + 1,
          m[2] == null ? null : int.parse(m[2]!),
        ),
      ),
      if (w == _english)
        () => find(
          _re(
            '(?:(?:${w.onDay}) )?(?:${w.months[i]}) '
            '(\\d{1,2})(?:st|nd|rd|th)?(?!:)(?:,? (\\d{4}))?',
          ),
          (m) => _calendar(
            int.parse(m[1]!),
            i + 1,
            m[2] == null ? null : int.parse(m[2]!),
          ),
        ),
    ],
    for (var i = 0; i < 7; i++)
      () => find(
        _re(
          '(?:(?:${w.onDay}) )?(?:${w.weekdays[i]})|'
          '(?:${w.onDay}) (?:${w.shortWeekdays[i]})',
        ),
        (_) {
          final days = (i + 1 - today.weekday) % 7;
          return _plus(days == 0 ? 7 : days);
        },
      ),
  ]);

  /// 2027-01-08, 8.1.2027 and 8.1. are the same in every language. Dates
  /// with slashes are left alone: they mean different days in the US.
  DateTime? _numericDate() => first([
    () => find(
      _re(r'(\d{4})-(\d{2})-(\d{2})'),
      (m) => _calendar(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!)),
    ),
    () => find(
      _re(r'(\d{1,2})\.(\d{1,2})\.(\d{4}|\d{2})?'),
      (m) => _calendar(
        int.parse(m[1]!),
        int.parse(m[2]!),
        m[3] == null ? null : int.parse(m[3]!),
      ),
    ),
  ]);

  // ---- times -------------------------------------------------------------

  int? _time(_Words w) => first([
    for (final MapEntry(key: pattern, value: atEnd) in w.times.entries)
      () => find(_re(pattern, end: atEnd ? _atEnd : _after), (m) {
        var h = int.parse(m.namedGroup('h')!);
        final names = m.groupNames;
        final minutes = names.contains('m') ? m.namedGroup('m') : null;
        final half = names.contains('p')
            ? m.namedGroup('p')?.toLowerCase()
            : null;
        if (half != null) {
          if (h < 1 || h > 12) return null;
          h = h % 12 + (half == 'pm' ? 12 : 0);
        }
        final min = int.parse(minutes ?? '0');
        return h > 23 || min > 59 ? null : h * 60 + min;
      }),
  ]);

  int? _length(_Words w) => find(_re(w.length), (m) {
    final n = int.parse(m.namedGroup('n')!);
    final minutes = m.namedGroup('hour') != null ? n * 60 : n;
    return minutes < 1 || minutes > 24 * 60 ? null : minutes;
  });
}
