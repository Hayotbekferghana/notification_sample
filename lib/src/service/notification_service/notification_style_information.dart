part of 'notification_service.dart';

Future<StyleInformation> _getStyleInformation({
  required String title,
  required String body,
  String? description,
}) async => BigTextStyleInformation(description ?? body, contentTitle: title);
