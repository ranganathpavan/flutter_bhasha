// ignore_for_file: avoid_print

/// Logs missing translation keys during development.
class MissingKeyLogger {
  MissingKeyLogger._();

  static final _reported = <String>{};

  /// Logs [key] once per app session (de-duplicates noisy output).
  static void log(String key, String languageCode) {
    final tag = '$languageCode:$key';
    if (_reported.add(tag)) {
      print(
          '[flutter_bhasha] Missing translation key "$key" for locale "$languageCode"');
    }
  }

  /// Clears the de-dup set (useful in tests).
  static void reset() => _reported.clear();
}
