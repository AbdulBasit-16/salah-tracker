import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  FlutterLocalNotificationsPlugin? _flutterLocalNotificationsPlugin;

  bool _isInitialized = false;

  Future<void> init() async {
    if (kIsWeb) return;
    if (_isInitialized) return;
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi')); // Fallback, should be set based on device timezone ideally, but local timezone is used via tz.local

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    await _flutterLocalNotificationsPlugin!.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap if needed
      },
    );

    _isInitialized = true;
  }

  Future<void> schedulePrayerAlarms(List<Map<String, dynamic>> alarms) async {
    if (kIsWeb) return;
    await init();
    await _flutterLocalNotificationsPlugin!.cancelAll();

    // Android 14+ requires exact alarm permission, but we handle it via permission_handler.
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'adhan_channel', // id
      'Adhan Alerts', // name
      channelDescription: 'Plays Adhan for obligatory prayers',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('adhan'),
      enableVibration: true,
    );

    const DarwinNotificationDetails darwinPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: darwinPlatformChannelSpecifics,
      macOS: darwinPlatformChannelSpecifics,
    );

    int id = 0;
    for (var alarm in alarms) {
      final String prayerName = alarm['name'];
      final DateTime time = alarm['time'];

      if (time.isAfter(DateTime.now())) {
        await _flutterLocalNotificationsPlugin!.zonedSchedule(
          id++,
          'Time for $prayerName',
          'It is time to offer your $prayerName salah.',
          tz.TZDateTime.from(time, tz.local),
          platformChannelSpecifics,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
      
      // Limit to 60 to avoid OS limit errors
      if (id >= 60) break;
    }
  }

  Future<void> cancelAll() async {
    if (kIsWeb || _flutterLocalNotificationsPlugin == null) return;
    await _flutterLocalNotificationsPlugin!.cancelAll();
  }
}
