import 'dart:ui';
import '../models/bhasha_locale.dart';

/// Detects the device's preferred locale and matches it against
/// the list of supported [BhashaLocale]s.
class LocaleDetector {
  const LocaleDetector._();

  /// Returns the best matching [BhashaLocale] from [supported] for the
  /// current device locale, or null if there's no match.
  static BhashaLocale? detect(List<BhashaLocale> supported) {
    final deviceLocales = PlatformDispatcher.instance.locales;
    for (final device in deviceLocales) {
      // Exact match: language + country.
      final exact = supported.firstWhereOrNull(
        (s) =>
            s.languageCode == device.languageCode &&
            s.countryCode == device.countryCode,
      );
      if (exact != null) return exact;

      // Language-only match.
      final lang = supported.firstWhereOrNull(
        (s) => s.languageCode == device.languageCode,
      );
      if (lang != null) return lang;
    }
    return null;
  }
}

extension _FirstWhereOrNull<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
