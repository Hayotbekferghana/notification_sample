// ignore_for_file: avoid_catches_without_on_clauses
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:notification_sample_app/firebase_options.dart';
import 'package:notification_sample_app/src/utils/extensions.dart';

part 'notification_channels.dart';

part 'notification_detail.dart';

part 'notification_style_information.dart';

late AndroidNotificationChannel defaultChannel;
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
InitializationSettings initializationSettings = const InitializationSettings(
  android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  iOS: DarwinInitializationSettings(),
);

sealed class NotificationService {
  const NotificationService._();

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

      final fcmToken = await FirebaseMessaging.instance.getToken();
      debugPrint('fcm_token: $fcmToken');

      await setupFlutterNotifications();
      listenOnMessage();
      backgroundNotification();
      await terminateNotification();
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } on Exception catch (e, s) {
      log('Firebase initialize error: $e $s');
    }
  }

  static Future<void> setupFlutterNotifications() async {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    if (Platform.isIOS) {
      await FirebaseMessaging.instance.requestPermission(announcement: true);
    }
    await _registerChannels();

    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static Future<void> listenOnMessage() async {
    FirebaseMessaging.onMessage.listen((event) => showFlutterNotification(event, 'foregroundNotification'));

    flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) async {
        debugPrint('onDidReceiveNotificationResponse payload: ${response.payload}');
      },
    );
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('A new onMessageOpenedApp event was published!');
    });
  }

  static Future<void> showFlutterNotification(RemoteMessage message, String fromWhere) async {
    debugPrint('Notification received $fromWhere "message.data": ${message.data}');
    final customMessage = _getMessageTitleBody(message);

    final details = await _getNotificationDetails(message, customMessage);
    if (customMessage.isNotEmpty && Platform.isAndroid) {
      await flutterLocalNotificationsPlugin.show(
        message.notification.hashCode,
        customMessage.title,
        customMessage.body,
        details,
        payload: jsonEncode(message.data),
      );
    }
  }

  static void backgroundNotification() {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  void _cancelAllNotifications() {
    flutterLocalNotificationsPlugin.cancelAll();
  }

  static Future<void> terminateNotification() async {
    final RemoteMessage? remoteMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (remoteMessage != null) {
      await showFlutterNotification(remoteMessage, 'terminateNotification');
    }
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('_firebaseMessagingBackgroundHandler ----');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.setupFlutterNotifications();
  await NotificationService.showFlutterNotification(message, '_firebaseMessagingBackgroundHandler');
}

class GetMessageTitleBody {
  const GetMessageTitleBody({required this.title, required this.body});

  final String title;
  final String body;

  bool get isNotEmpty => title.isNotEmpty || body.isNotEmpty;
}

GetMessageTitleBody _getMessageTitleBody(RemoteMessage message) {
  final String title = message.data['title'] ?? message.notification?.title ?? '';
  final String body = message.data['body'] ?? message.notification?.body ?? '';

  return GetMessageTitleBody(title: title, body: body.htmlToText);
}

// Future<void> _subscribeToTopic(String topicName) async {
//   try {
//     await FirebaseMessaging.instance.subscribeToTopic(topicName);
//   } catch (e, s) {
//     debugPrint('Firebase subscribing to topic error: $e $s');
//   }
// }
