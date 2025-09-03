import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Initialize Firebase
    await Firebase.initializeApp();
    await _firebaseMessaging.requestPermission();

    // Initialize local notifications
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(settings);

    // Firebase message handling
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');

      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
      }
    });
  }

  static Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }

  static Future<void> sendRainAlert(String cityName) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'rain_alert_channel',
      'Rain Alerts',
      channelDescription: 'Notifications for upcoming rain',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      0,
      '🌧️ Rain Alert',
      'Rain is forecasted for $cityName tomorrow. Don\'t forget your umbrella!',
      details,
    );

    print('Rain alert notification sent for $cityName!');
  }

  static Future<void> sendRealTimeRainAlert(String cityName) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'realtime_rain_alert_channel',
      'Real-time Rain Alerts',
      channelDescription: 'Immediate notifications when rain starts',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      sound: RawResourceAndroidNotificationSound('notification'),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      1,
      '🌧️ It\'s Raining Now!',
      'Rain has started in $cityName. Stay dry!',
      details,
    );

    print('Real-time rain alert notification sent for $cityName!');
  }
}
