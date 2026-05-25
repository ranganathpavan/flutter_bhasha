import 'package:shared_preferences/shared_preferences.dart';

/// Persists the selected locale code using [SharedPreferences].
abstract class LocaleStorage {
  Future<String?> loadLocale();
  Future<void> saveLocale(String languageCode);
  Future<void> clearLocale();
}

class SharedPrefsLocaleStorage implements LocaleStorage {
  static const _key = 'flutter_bhasha_locale';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<String?> loadLocale() async {
    final prefs = await _instance;
    return prefs.getString(_key);
  }

  @override
  Future<void> saveLocale(String languageCode) async {
    final prefs = await _instance;
    await prefs.setString(_key, languageCode);
  }

  @override
  Future<void> clearLocale() async {
    final prefs = await _instance;
    await prefs.remove(_key);
  }
}
