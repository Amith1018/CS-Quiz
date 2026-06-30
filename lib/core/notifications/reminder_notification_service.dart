import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class ReminderNotificationService {
  ReminderNotificationService._();

  static final ReminderNotificationService instance =
      ReminderNotificationService._();

  static const _reminderId = 3001;
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    await _configureLocalTimezone();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const macos = DarwinInitializationSettings();
    const linux = LinuxInitializationSettings(
      defaultActionName: 'Open CS Quiz',
    );

    await _notifications.initialize(
      settings: const InitializationSettings(
        android: android,
        iOS: ios,
        macOS: macos,
        linux: linux,
      ),
    );
    await _requestPermissions();
    _initialized = true;
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String sound,
  }) async {
    await initialize();
    final canUseExactAlarm = await _requestAndroidAlarmPermission();
    await _notifications.cancel(id: _reminderId);

    await _notifications.zonedSchedule(
      id: _reminderId,
      title: 'CS Quiz alarm',
      body: 'Your app reminder time is start. Be ready.',
      scheduledDate: _nextInstanceOf(hour: hour, minute: minute),
      notificationDetails: _notificationDetails(sound),
      androidScheduleMode: canUseExactAlarm
          ? AndroidScheduleMode.alarmClock
          : AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelReminder() async {
    await initialize();
    await _notifications.cancel(id: _reminderId);
  }

  Future<void> _configureLocalTimezone() async {
    if (kIsWeb) return;
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } on Object {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  Future<void> _requestPermissions() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestNotificationsPermission();
    await _requestAndroidAlarmPermission();

    final ios = _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);

    final macos = _notifications
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    await macos?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<bool> _requestAndroidAlarmPermission() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return true;
    return await android.requestExactAlarmsPermission() ?? true;
  }

  NotificationDetails _notificationDetails(String sound) {
    final channelName = switch (sound) {
      'bell' => 'Bell reminders',
      'soft' => 'Soft reminders',
      _ => 'Alarm reminders',
    };

    return NotificationDetails(
      android: AndroidNotificationDetails(
        'cs_quiz_${sound}_reminders',
        channelName,
        channelDescription: 'Daily CS Quiz reminder alarms',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        playSound: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
        vibrationPattern: Int64List.fromList(<int>[
          0,
          800,
          300,
          800,
          300,
          1200,
        ]),
        fullScreenIntent: true,
        additionalFlags: Int32List.fromList(<int>[4]),
        ticker: 'CS Quiz alarm',
        visibility: NotificationVisibility.public,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      macOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      linux: LinuxNotificationDetails(
        urgency: LinuxNotificationUrgency.critical,
        category: LinuxNotificationCategory.device,
      ),
    );
  }

  tz.TZDateTime _nextInstanceOf({required int hour, required int minute}) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
