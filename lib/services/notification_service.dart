
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  static const int _dailyReminderId = 1;

  // Инициализация уведомлений
  static Future<void> initialize() async {
    tz.initializeTimeZones();

    final timeZone = await FlutterTimezone.getLocalTimezone();

    final timeZoneName = timeZone.identifier == 'GMT'
        ? 'Etc/GMT'
        : timeZone.identifier;

    tz.setLocalLocation(tz.getLocation(timeZoneName));

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const initializationSettings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings: initializationSettings,
    );
  }

  // Запрос разрешения на уведомления
  static Future<bool> requestPermission() async {
    final androidImplementation =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final granted =
    await androidImplementation?.requestNotificationsPermission();

    return granted ?? false;
  }

  // Ежедневное напоминание
  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'daily_reminder_channel',
      'Напоминания о занятиях',
      channelDescription: 'Ежедневные напоминания об изучении английского',
      importance: Importance.high,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      id: _dailyReminderId,
      title: 'Время изучать английский!',
      body: 'Повтори несколько слов в LexiCards сегодня.',
      scheduledDate: scheduledDate,
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Отмена напоминания
  static Future<void> cancelDailyReminder() async {
    await _notifications.cancel(
      id: _dailyReminderId,
    );
  }
}
