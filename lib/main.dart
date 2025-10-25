import 'package:flutter/material.dart';
import 'package:notification_sample_app/src/presentation/main_page/main_page.dart';
import 'package:permission_handler/permission_handler.dart';

import 'src/service/notification_service/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await NotificationService.initialize();
  } on Exception catch (e) {
    debugPrint('NotificationService initialize error: $e');
  }
  await _getPermissions();

  runApp(const NotificationSampleApp());
}

class NotificationSampleApp extends StatelessWidget {
  const NotificationSampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: "Notification Sample App",
    debugShowCheckedModeBanner: false,
    builder: (_, child) => MainPage(),
  );
}

Future<void> _getPermissions() async {
  try {
    await Permission.notification.isDenied.then((value) {
      if (value) {
        Permission.notification.request();
      }
    });
  } catch (e) {
    debugPrint('Get notification permission error: $e');
  }
}
