import '../models/bhasha_config.dart';
import '../models/translation_map.dart';
import '../utils/interpolator.dart';
import '../utils/missing_key_logger.dart';

/// Core translation engine.
///
/// Given the active [TranslationMap] (and an optional fallback), translates
/// keys with parameter interpolation and configurable missing-key handling.
class Translator {
  Translator({required this.config});

  final BhashaConfig config;

  TranslationMap? _active;
  TranslationMap? _fallback;

  void setActive(TranslationMap map) => _active = map;
  void setFallback(TranslationMap map) => _fallback = map;

  /// Translates [key], substituting [params] placeholders.
  ///
  /// Resolution order:
  ///   1. Active locale map
  ///   2. Fallback locale map
  ///   3. [MissingKeyBehavior]
  String translate(String key, {Map<String, dynamic>? params}) {
    final raw = _active?.get(key) ?? _fallback?.get(key);

    if (raw != null) {
      return Interpolator.interpolate(raw, params);
    }

    if (config.logMissingKeys) {
      MissingKeyLogger.log(key, _active?.languageCode ?? '?');
    }

    return switch (config.missingKeyBehavior) {
      MissingKeyBehavior.returnKey => key,
      MissingKeyBehavior.returnEmpty => '',
      MissingKeyBehavior.throwError =>
        throw StateError('[flutter_bhasha] Missing translation key: "$key"'),
    };
  }

  /// Whether the active map has [key].
  bool hasKey(String key) => _active?.has(key) ?? false;
}
