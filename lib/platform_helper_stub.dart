import 'dart:async';
import 'package:flutter/services.dart';

class PlatformHelper {
  static final Map<String, String> _mem = {};
  static const _channel = MethodChannel('echo_lanka/launcher');

  static String? getLocalStorage(String key) => _mem[key];

  static void setLocalStorage(String key, String value) {
    _mem[key] = value;
  }

  static void openUrl(String url) {
    try {
      _channel.invokeMethod('openUrl', {'url': url});
    } catch (_) {}
  }

  static void printPage() {}

  static String getCurrentUrl() => 'https://pawani334.github.io/echo-lanka-horascop/';

  static Future<Map<String, String>?> pickImageFile() async {
    return {'name': 'kendara_book_scan.jpg', 'dataUrl': ''};
  }
}
