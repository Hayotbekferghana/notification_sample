part of 'notification_service.dart';

Future<NotificationDetails> _getNotificationDetails(RemoteMessage message, GetMessageTitleBody customMessage) async {
  final styleInformation = await _getStyleInformation(
    title: customMessage.title,
    body: customMessage.body,
  );

  return NotificationDetails(
    android: AndroidNotificationDetails(
      _getChannelId(),
      _getChannelName(),
      channelDescription: _getChannelDescription(),
      styleInformation: styleInformation,
      icon: '@mipmap/ic_launcher',
      priority: Priority.high,
      importance: Importance.high,
      visibility: NotificationVisibility.public,
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );
}
