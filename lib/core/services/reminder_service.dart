import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// timezone arrives with the approved flutter_local_notifications plugin;
// importing it directly is required for TZDateTime scheduling.
// ignore: depend_on_referenced_packages
import 'package:timezone/data/latest_all.dart' as tz_data;
// ignore: depend_on_referenced_packages
import 'package:timezone/timezone.dart' as tz;

/// Daily local reading reminder. Local only — no server push, no account.
/// Inexact scheduling on Android so no exact-alarm permission is needed;
/// the owner picks the time and grants the notification permission.
class ReminderService {
  ReminderService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int reminderId = 7001;
  static const int quoteId = 7002;

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    _initialized = true;
  }

  /// Requests the OS notification permission. Returns true when granted
  /// (or when the platform needs none).
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? true;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(alert: true, sound: true) ?? true;
    }
    return true;
  }

  /// Schedules (or reschedules) the daily reminder at [hour]:[minute]
  /// local time. The instant is converted to UTC for TZDateTime so no
  /// extra timezone-name package is needed; daily repeat keeps the time.
  Future<void> scheduleDaily({
    required int hour,
    required int minute,
    required String title,
    required String body,
    int id = reminderId,
  }) async {
    await _ensureInitialized();
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) {
      next = next.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(next.toUtc(), tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'raff_reading_reminder',
          'Reading reminder',
          channelDescription: 'Daily reminder to keep reading on Raff',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancel() async {
    await _ensureInitialized();
    await _plugin.cancel(id: reminderId);
  }

  Future<void> cancelQuote() async {
    await _ensureInitialized();
    await _plugin.cancel(id: quoteId);
  }
}
