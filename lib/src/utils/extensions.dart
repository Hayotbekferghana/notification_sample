import 'package:intl/intl.dart';

extension StringExtension on String {
  String get htmlToText => Bidi.stripHtmlIfNeeded(this);
}
