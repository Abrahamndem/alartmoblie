import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:alarttrade/core/network/api_service.dart';

/// Top-level background message handler for FCM
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Handling a background message: ${message.messageId}");

  // Initialize the notification service to play alarm & show notification
  final service = NotificationService();
  await service.init();

  // Extract data from background message
  final symbol = message.data['symbol'] ?? 'UNKNOWN';
  await service.triggerSignalAlert(symbol);
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    // 1. Initialize Local Notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    if (!kIsWeb) {
      await (_flutterLocalNotificationsPlugin as dynamic).initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // Handle notification tap here, e.g. navigate to CoinDetailsScreen
        },
      );
    }

    // 2. Initialize Firebase Messaging
    if (!kIsWeb) {
      await Firebase.initializeApp();

      // Request permissions
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Register Background Handler
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);

      // Register Foreground Handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Got a message whilst in the foreground!');
        debugPrint('Message data: ${message.data}');

        final symbol = message.data['symbol'] ?? 'UNKNOWN';
        triggerSignalAlert(symbol);
      });

      // Fetch FCM Token to send to backend
      final fcmToken = await messaging.getToken();
      if (fcmToken != null) {
        debugPrint("FCM Token: $fcmToken");
        await ApiService().updateFcmToken(fcmToken);
      }
    }

    _isInitialized = true;
  }

  /// Triggers both a system notification and a loud alarm sound
  Future<void> triggerSignalAlert(String symbol) async {
    await playAlarm();
    await showNotification(
      id: symbol.hashCode,
      title: 'Trading Setup Detected',
      body: 'Coin: $symbol\nTimeframe: 4H\nTap to View Quality Analysis',
    );
  }

  Future<void> playAlarm() async {
    try {
      // In production, use a local asset: await _audioPlayer.play(AssetSource('sounds/alarm.mp3'));
      // Web browsers require user interaction before playing audio, so this might fail in strict environments
      await _audioPlayer.play(UrlSource(
          'https://actions.google.com/sounds/v1/alarms/beep_short.ogg'));
    } catch (e) {
      debugPrint('Failed to play alarm: $e');
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!_isInitialized) await init();

    if (kIsWeb) return; // Skip native local notifications on Web

    AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'alarttrade_signals',
      'Alarttrade Signals',
      channelDescription: 'Notifications for high probability trading setups',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      enableLights: true,
      enableVibration: true,
    );

    DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    if (!kIsWeb) {
      await (_flutterLocalNotificationsPlugin as dynamic).show(
        id,
        title,
        body,
        platformChannelSpecifics,
      );
    }
  }
}
