import 'package:flutter/material.dart';
import 'bhasha_locale.dart';

/// Configuration object passed to [BhashaController.initialize].
class BhashaConfig {
  const BhashaConfig({
    required this.supportedLocales,
    required this.fallbackLocale,
    this.assetPath = 'packages/flutter_bhasha/assets/translations',
    this.persistLocale = true,
    this.useDeviceLocale = true,
    this.missingKeyBehavior = MissingKeyBehavior.returnKey,
    this.logMissingKeys = true,
  });

  /// All locales that the app supports.
  final List<BhashaLocale> supportedLocales;

  /// Used when no stored or device locale matches [supportedLocales].
  final BhashaLocale fallbackLocale;

  /// Directory inside the Flutter asset bundle where JSON files live.
  ///
  /// Files are expected at `$assetPath/<languageCode>.json`.
  final String assetPath;

  /// Whether to persist the selected locale across app restarts.
  final bool persistLocale;

  /// Detect and apply the device locale on first launch.
  final bool useDeviceLocale;

  /// What to render when a translation key is missing.
  final MissingKeyBehavior missingKeyBehavior;

  /// Print a warning to the console when a key is missing.
  final bool logMissingKeys;

  /// Convenience: Flutter [Locale] list for [MaterialApp.supportedLocales].
  List<Locale> get flutterLocales =>
      supportedLocales.map((l) => l.toLocale()).toList();
}

/// Controls what is returned when a translation key has no entry.
enum MissingKeyBehavior {
  /// Return the raw key string, e.g. "auth.login".
  returnKey,

  /// Return an empty string.
  returnEmpty,

  /// Throw a [StateError] (useful during development).
  throwError,
}
