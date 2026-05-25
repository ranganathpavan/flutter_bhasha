/// Holds the flat key→value translation map for a single locale.
///
/// Nested JSON is flattened using dot-notation keys:
///   { "auth": { "login": "Login" } }  →  "auth.login" → "Login"
class TranslationMap {
  const TranslationMap({
    required this.languageCode,
    required this.translations,
  });

  final String languageCode;

  /// Flat dot-notation key to translated string.
  final Map<String, String> translations;

  /// Look up [key]; returns null when missing.
  String? get(String key) => translations[key];

  /// Whether this map contains [key].
  bool has(String key) => translations.containsKey(key);

  /// Number of translation entries.
  int get length => translations.length;

  /// Creates an empty map for [languageCode].
  factory TranslationMap.empty(String languageCode) =>
      TranslationMap(languageCode: languageCode, translations: const {});
}
