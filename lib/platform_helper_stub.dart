class PlatformHelper {
  static final Map<String, String> _mem = {};

  static String? getLocalStorage(String key) => _mem[key];

  static void setLocalStorage(String key, String value) {
    _mem[key] = value;
  }

  static void openUrl(String url) {}

  static void printPage() {}

  static String getCurrentUrl() => 'https://pawani334.github.io/echo-lanka-horascop/';
}
