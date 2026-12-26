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

  static void printHtml(String title, String html) {
    try {
      _channel.invokeMethod('printHtml', {'title': title, 'html': html});
    } catch (_) {}
  }

  static String getCurrentUrl() => 'https://pawani334.github.io/echo-lanka-horascop/';

  static Future<bool> requestNotificationPermission() async {
    try {
      final res = await _channel.invokeMethod<bool>('requestNotificationPermission');
      return res ?? true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> requestCameraPermission() async {
    try {
      final res = await _channel.invokeMethod<bool>('requestCameraPermission');
      return res ?? true;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, String>?> pickImageFile({bool fromCamera = false}) async {
    try {
      final method = fromCamera ? 'pickImageCamera' : 'pickImageGallery';
      final res = await _channel.invokeMapMethod<String, dynamic>(method);
      if (res == null) return null;
      return {
        'name': res['name']?.toString() ?? 'kendara_scan.jpg',
        'dataUrl': res['dataUrl']?.toString() ?? '',
      };
    } catch (_) {
      return null;
    }
  }
}
