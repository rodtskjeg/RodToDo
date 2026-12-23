import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminder.dart';

/// Shows notifications for tasks. Everything stays on the device.
abstract interface class ReminderScheduler {
  /// Asks the user if needed. Returns whether notifications are allowed.
  Future<bool> requestPermission();

  /// Replaces all planned notifications with [reminders].
  Future<void> schedule(List<Reminder> reminders);

  /// Task ids of tapped notifications, including the one that started the
  /// app.
  Stream<int> get opened;
}

/// Does nothing; for tests and when reminders are switched off.
class NoReminders implements ReminderScheduler {
  const NoReminders();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> schedule(List<Reminder> reminders) async {}

  @override
  Stream<int> get opened => const Stream.empty();
}

class LocalReminders implements ReminderScheduler {
  /// [channelName] is the name of the category in Android's settings.
  LocalReminders({required this.channelName});

  final String channelName;
  final _plugin = FlutterLocalNotificationsPlugin();
  final _opened = StreamController<int>();
  late final Future<void> _ready = _init();

  @override
  Stream<int> get opened {
    _ready.ignore(); // Starts it; errors surface in the calls below.
    return _opened.stream;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _init() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // Ask when the user sets the first reminder, not at the first start.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onTap,
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch != null && launch.didNotificationLaunchApp) {
      final response = launch.notificationResponse;
      if (response != null) _onTap(response);
    }
  }

  void _onTap(NotificationResponse response) {
    final id = int.tryParse(response.payload ?? '');
    if (id != null) _opened.add(id);
  }

  @override
  Future<bool> requestPermission() async {
    await _ready;
    final android = _android;
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> schedule(List<Reminder> reminders) async {
    await _ready;
    // Read every time: the phone may have travelled.
    final zone = await FlutterTimezone.getLocalTimezone();
    final location = tz.getLocation(zone.identifier);
    // Android 14+ grants exact alarms only in the system settings. Without
    // them a reminder may come some minutes late.
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    await _plugin.cancelAllPendingNotifications();
    for (final (i, r) in reminders.indexed) {
      final at = r.at;
      final when = tz.TZDateTime(
        location,
        at.year,
        at.month,
        at.day,
        at.hour,
        at.minute,
      );
      if (!when.isAfter(tz.TZDateTime.now(location))) continue;
      await _plugin.zonedSchedule(
        id: i,
        title: r.title,
        scheduledDate: when,
        payload: '${r.taskId}',
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'reminders',
            channelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    }
  }
}
