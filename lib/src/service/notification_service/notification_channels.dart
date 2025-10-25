// ignore_for_file: avoid_catches_without_on_clauses

part of 'notification_service.dart';

String _getChannelId() => defaultChannel.id;

String _getChannelName() => defaultChannel.name;

String _getChannelDescription() => defaultChannel.description ?? '';

Future<void> _registerChannels() async {
  defaultChannel = const AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description: 'This channel is used for important notifications.', // description
    importance: Importance.max,
  );
}
