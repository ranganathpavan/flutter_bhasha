import 'package:flutter/material.dart';

/// Represents a supported locale with its display metadata.
class BhashaLocale {
  const BhashaLocale({
    required this.languageCode,
    this.countryCode,
    required this.displayName,
    this.nativeName,
    this.textDirection = TextDirection.ltr,
    this.flagEmoji,
  });

  /// BCP-47 language code, e.g. "en", "te", "ar".
  final String languageCode;

  /// Optional ISO 3166-1 alpha-2 country code, e.g. "US", "IN".
  final String? countryCode;

  /// Human-readable name in English, e.g. "English", "Telugu".
  final String displayName;

  /// Name of the language written in that language itself, e.g. "తెలుగు".
  final String? nativeName;

  /// Text direction for this locale.
  final TextDirection textDirection;

  /// Optional flag emoji for UI display, e.g. "🇺🇸".
  final String? flagEmoji;

  /// Whether this locale is right-to-left.
  bool get isRTL => textDirection == TextDirection.rtl;

  /// Converts to Flutter's [Locale].
  Locale toLocale() => Locale(languageCode, countryCode);

  /// Creates a [BhashaLocale] from a Flutter [Locale].
  factory BhashaLocale.fromLocale(Locale locale) {
    return BhashaLocale(
      languageCode: locale.languageCode,
      countryCode: locale.countryCode,
      displayName: locale.languageCode,
    );
  }

  /// The canonical locale key used to load translation assets.
  String get assetKey =>
      countryCode != null ? '${languageCode}_$countryCode' : languageCode;

  @override
  bool operator ==(Object other) =>
      other is BhashaLocale &&
      languageCode == other.languageCode &&
      countryCode == other.countryCode;

  @override
  int get hashCode => Object.hash(languageCode, countryCode);

  @override
  String toString() =>
      'BhashaLocale($languageCode${countryCode != null ? '_$countryCode' : ''})';
}
