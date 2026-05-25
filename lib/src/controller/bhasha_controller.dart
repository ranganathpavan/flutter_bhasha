import 'package:flutter/material.dart';
import '../models/bhasha_config.dart';
import '../models/bhasha_locale.dart';
import '../services/locale_detector.dart';
import '../services/translation_loader.dart';
import '../services/translator.dart';
import '../storage/locale_storage.dart';

/// Central controller for flutter_bhasha.
///
/// Holds the active locale, loads translations, and exposes [translate].
/// It extends [ChangeNotifier] so that Provider can rebuild the widget tree
/// whenever the locale changes.
class BhashaController extends ChangeNotifier {
  BhashaController._({
    required BhashaConfig config,
    required LocaleStorage storage,
    TranslationLoader? loader,
  })  : _config = config,
        _storage = storage,
        _loader = loader ?? TranslationLoader(),
        _translator = Translator(config: config),
        _currentLocale = config.fallbackLocale;

  // ── Singleton ────────────────────────────────────────────────────────────
  static BhashaController? _instance;

  static BhashaController get instance {
    assert(_instance != null,
        'BhashaController not initialised. Call BhashaController.initialize() first.');
    return _instance!;
  }

  /// Initializes the singleton. Safe to call multiple times (no-op after first).
  static Future<BhashaController> initialize({
    required BhashaConfig config,
    LocaleStorage? storage,
    TranslationLoader? loader,
  }) async {
    if (_instance != null) return _instance!;
    final ctrl = BhashaController._(
      config: config,
      storage: storage ?? SharedPrefsLocaleStorage(),
      loader: loader,
    );
    _instance = ctrl;
    await ctrl._bootstrap();
    return ctrl;
  }

  /// Resets the singleton (useful in tests).
  static void reset() => _instance = null;

  // ── Fields ────────────────────────────────────────────────────────────────
  final BhashaConfig _config;
  final LocaleStorage _storage;
  final TranslationLoader _loader;
  final Translator _translator;

  BhashaLocale _currentLocale;
  bool _isLoading = false;

  // ── Getters ───────────────────────────────────────────────────────────────
  BhashaLocale get currentLocale => _currentLocale;
  bool get isLoading => _isLoading;
  bool get isRTL => _currentLocale.isRTL;
  TextDirection get textDirection => _currentLocale.textDirection;
  List<BhashaLocale> get supportedLocales => _config.supportedLocales;
  BhashaConfig get config => _config;

  // ── Bootstrap ─────────────────────────────────────────────────────────────
  Future<void> _bootstrap() async {
    // Preload fallback translations.
    await _loadTranslations(_config.fallbackLocale);

    BhashaLocale target = _config.fallbackLocale;

    // 1. Persisted preference wins.
    if (_config.persistLocale) {
      final saved = await _storage.loadLocale();
      if (saved != null) {
        final match = _findLocale(saved);
        if (match != null) target = match;
      }
    }

    // 2. Device locale (only if nothing was persisted).
    if (target == _config.fallbackLocale && _config.useDeviceLocale) {
      final detected = LocaleDetector.detect(_config.supportedLocales);
      if (detected != null) target = detected;
    }

    await _applyLocale(target, persist: false);
  }

  // ── Public API ────────────────────────────────────────────────────────────

  /// Switches the app to [locale] and persists the preference.
  Future<void> setLocale(BhashaLocale locale) async {
    assert(
      _config.supportedLocales.contains(locale),
      'Locale $locale is not in BhashaConfig.supportedLocales.',
    );
    if (locale == _currentLocale) return;
    await _applyLocale(locale, persist: _config.persistLocale);
  }

  /// Switches by language code string, e.g. `"te"`.
  Future<void> setLocaleByCode(String code) async {
    final locale = _findLocale(code);
    if (locale != null) await setLocale(locale);
  }

  /// Clears the stored locale preference and reverts to the fallback.
  Future<void> resetLocale() async {
    await _storage.clearLocale();
    await _applyLocale(_config.fallbackLocale, persist: false);
  }

  /// Translates [key] with optional named [params].
  ///
  /// Example:
  ///   controller.translate("welcome", params: {"name": "Ranganath Pavan"})
  String translate(String key, {Map<String, dynamic>? params}) =>
      _translator.translate(key, params: params);

  // ── Internals ─────────────────────────────────────────────────────────────

  Future<void> _applyLocale(BhashaLocale locale,
      {required bool persist}) async {
    _isLoading = true;
    notifyListeners();

    await _loadTranslations(locale);
    _currentLocale = locale;

    if (persist) await _storage.saveLocale(locale.assetKey);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadTranslations(BhashaLocale locale) async {
    final map = await _loader.load(
      languageCode: locale.assetKey,
      assetPath: _config.assetPath,
    );
    final fallbackMap = await _loader.load(
      languageCode: _config.fallbackLocale.assetKey,
      assetPath: _config.assetPath,
    );
    _translator.setActive(map);
    _translator.setFallback(fallbackMap);
  }

  BhashaLocale? _findLocale(String code) {
    try {
      return _config.supportedLocales
          .firstWhere((l) => l.assetKey == code || l.languageCode == code);
    } catch (_) {
      return null;
    }
  }
}
