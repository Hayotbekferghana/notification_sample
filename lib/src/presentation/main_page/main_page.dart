import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

part 'main_page_mixin.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with _MainPageMixin {
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      centerTitle: true,
      title: Text('MainPage'),
    ),
    body: Align(
      alignment: Alignment.topCenter,
      child: (token.isNotEmpty)
          ? Padding(
              padding: EdgeInsets.all(16),
              child: TextField(
                controller: TextEditingController(text: token),
                maxLines: 6,
                decoration: InputDecoration(
                  label: Text('Fcm token'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  fillColor: Colors.white,
                  filled: true,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: token));
                    },
                  ),
                ),
              ),
            )
          : SizedBox(),
    ),
  );
}
