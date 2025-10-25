part of 'main_page.dart';

mixin _MainPageMixin on State<MainPage> {
  String token = '';

  @override
  void initState() {
    _getToken();
    super.initState();
  }

  Future<void> _getToken() async {
    try {
      token = await FirebaseMessaging.instance.getToken() ?? '';
    } catch (e, s) {
      debugPrint('error occurred while getting fcm: $e,$s');
      token = '';
    }
    setState(() {});
  }
}
