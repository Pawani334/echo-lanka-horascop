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

  static String getCurrentUrl() {
    try {
      return web.window.location.href;
    } catch (_) {
      return 'https://pawani334.github.io/echo-lanka-horascop/';
    }
  }
}
