import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

class PlatformHelper {
  static String? getLocalStorage(String key) {
    try {
      return web.window.localStorage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  static void setLocalStorage(String key, String value) {
    try {
      web.window.localStorage.setItem(key, value);
    } catch (_) {}
  }

  static void openUrl(String url) {
    try {
      web.window.open(url, '_blank');
    } catch (_) {}
  }

  static void printPage() {
    try {
      web.window.print();
    } catch (_) {}
  }

  static void printHtml(String title, String html) {
    try {
      web.window.print();
    } catch (_) {}
  }

  static String getCurrentUrl() {
    try {
      return web.window.location.href;
    } catch (_) {
      return 'https://pawani334.github.io/echo-lanka-horascop/';
    }
  }

  static Future<bool> requestNotificationPermission() async {
    try {
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> requestCameraPermission() async => true;

  static Future<Map<String, String>?> pickImageFile({bool fromCamera = false}) async {
    final completer = Completer<Map<String, String>?>();
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = 'image/*';
    if (fromCamera) {
      input.setAttribute('capture', 'environment');
    }
    input.onChange.listen((_) {
      final files = input.files;
      if (files == null || files.length == 0) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }
      final file = files.item(0)!;
      final reader = web.FileReader();
      reader.onLoadEnd.listen((_) {
        final res = reader.result;
        final dataUrl = res != null ? (res as JSString).toDart : '';
        if (!completer.isCompleted) {
          completer.complete({'name': file.name, 'dataUrl': dataUrl});
        }
      });
      reader.readAsDataURL(file);
    });
    input.click();
    return completer.future;
  }
}
