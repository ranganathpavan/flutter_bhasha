import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/translation_map.dart';
import '../utils/json_flattener.dart';

/// Loads and caches JSON translation files from the asset bundle.
class TranslationLoader {
  TranslationLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  // In-memory cache: languageCode → TranslationMap
  final _cache = <String, TranslationMap>{};

  /// Loads translations for [languageCode] from [assetPath].
  ///
  /// Returns a cached result on subsequent calls.
  Future<TranslationMap> load({
    required String languageCode,
    required String assetPath,
  }) async {
    if (_cache.containsKey(languageCode)) return _cache[languageCode]!;

    final path = '$assetPath/$languageCode.json';
    try {
      final raw = await _bundle.loadString(path);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final flat = JsonFlattener.flatten(json);
      final map =
          TranslationMap(languageCode: languageCode, translations: flat);
      _cache[languageCode] = map;
      return map;
    } catch (e) {
      // Return empty map so the app never crashes on a missing file.
      return TranslationMap.empty(languageCode);
    }
  }

  /// Pre-warms the cache for several locales in parallel.
  Future<void> preload({
    required List<String> languageCodes,
    required String assetPath,
  }) async {
    await Future.wait(
      languageCodes.map((c) => load(languageCode: c, assetPath: assetPath)),
    );
  }

  /// Evicts [languageCode] from the cache (forces reload on next access).
  void evict(String languageCode) => _cache.remove(languageCode);

  /// Clears the entire cache.
  void clearCache() => _cache.clear();
}
