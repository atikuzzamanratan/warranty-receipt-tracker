import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
// `latest.dart` is enough for scheduling and loads faster than `latest_all`.
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_notification_port.dart';
import 'reminder_permission_status.dart';

class FlutterReminderNotifications implements ReminderNotificationPort {
  FlutterReminderNotifications({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const _channelId = 'warranty_reminders';
  static const _channelName = 'Warranty reminders';
  static const _channelDescription =
      'Nudges before a recorded warranty end date';

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.local);
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: android);
    await _plugin.initialize(settings: initSettings);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.defaultImportance,
      ),
    );

    _initialized = true;
  }

  @override
  Future<ReminderPermissionStatus> permissionStatus() async {
    if (!Platform.isAndroid) return ReminderPermissionStatus.unsupported;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final enabled = await android?.areNotificationsEnabled();
    if (enabled == null) return ReminderPermissionStatus.notDetermined;
    return enabled
        ? ReminderPermissionStatus.granted
        : ReminderPermissionStatus.denied;
  }

  @override
  Future<ReminderPermissionStatus> requestPermission() async {
    if (!Platform.isAndroid) return ReminderPermissionStatus.unsupported;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission() ?? false;
    return granted
        ? ReminderPermissionStatus.granted
        : ReminderPermissionStatus.denied;
  }

  @override
  Future<void> cancelIds(Iterable<int> ids) async {
    for (final id in ids) {
      await _plugin.cancel(id: id);
    }
  }

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<void> schedule(ScheduledReminder reminder) async {
    await initialize();
    final when = tz.TZDateTime.from(reminder.fireAt, tz.local);
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id: reminder.id,
      title: reminder.title,
      body: reminder.body,
      scheduledDate: when,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          styleInformation: BigTextStyleInformation(reminder.body),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: reminder.productId,
    );
  }

  @override
  Future<void> replaceAll(List<ScheduledReminder> reminders) async {
    await initialize();
    await cancelAll();
    for (final reminder in reminders) {
      await schedule(reminder);
    }
  }
}
