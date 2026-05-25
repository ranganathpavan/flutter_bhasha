import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bhasha/flutter_bhasha.dart';

// ── Fake asset bundle ─────────────────────────────────────────────────────

class _FakeBundle extends CachingAssetBundle {
  static const _assets = {
    'assets/translations/en.json':
        '{"hello":"Hello","welcome":"Welcome, {name}!","auth":{"login":"Login"}}',
    'assets/translations/te.json':
        '{"hello":"హలో","welcome":"స్వాగతం, {name}!","auth":{"login":"లాగిన్"}}',
    'assets/translations/ar.json':
        '{"hello":"مرحبا","welcome":"مرحباً، {name}!"}',
  };

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final data = _assets[key];
    if (data == null) throw FlutterError('Asset not found: $key');
    return data;
  }

  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(
      Uint8List.fromList(loadString(key).toString().codeUnits));
}

// ── No-op storage double ──────────────────────────────────────────────────

class _NoOpStorage implements LocaleStorage {
  @override
  Future<String?> loadLocale() async => null;
  @override
  Future<void> saveLocale(String languageCode) async {}
  @override
  Future<void> clearLocale() async {}
}

// ── Shared locale constants ───────────────────────────────────────────────

const enLocale = BhashaLocale(languageCode: 'en', displayName: 'English');
const teLocale = BhashaLocale(languageCode: 'te', displayName: 'Telugu');
const arLocale = BhashaLocale(
  languageCode: 'ar',
  displayName: 'Arabic',
  textDirection: TextDirection.rtl,
);

// ── Tests ─────────────────────────────────────────────────────────────────

void main() {
  setUp(() {
    BhashaController.reset();
    MissingKeyLogger.reset();
  });

  // ── JsonFlattener ─────────────────────────────────────────────────────────
  group('JsonFlattener', () {
    test('flattens nested keys with dot notation', () {
      final result = JsonFlattener.flatten({
        'auth': {'login': 'Login', 'logout': 'Logout'},
        'hello': 'Hello',
      });
      expect(result['auth.login'], 'Login');
      expect(result['auth.logout'], 'Logout');
      expect(result['hello'], 'Hello');
    });

    test('handles deeply nested keys', () {
      final result = JsonFlattener.flatten({
        'a': {
          'b': {'c': 'deep'}
        }
      });
      expect(result['a.b.c'], 'deep');
    });

    test('coerces non-string values to string', () {
      final result = JsonFlattener.flatten({'count': 42, 'flag': true});
      expect(result['count'], '42');
      expect(result['flag'], 'true');
    });
  });

  // ── Interpolator ──────────────────────────────────────────────────────────
  group('Interpolator', () {
    test('replaces single placeholder', () {
      expect(
        Interpolator.interpolate('Hello, {name}!', {'name': 'Ranganath Pavan'}),
        'Hello, Ranganath Pavan!',
      );
    });

    test('replaces multiple placeholders', () {
      expect(
        Interpolator.interpolate('{greeting}, {name}!', {
          'greeting': 'Hey',
          'name': 'Priya',
        }),
        'Hey, Priya!',
      );
    });

    test('leaves unknown placeholders intact', () {
      expect(Interpolator.interpolate('Hello, {unknown}!', {}),
          'Hello, {unknown}!');
    });

    test('returns template unchanged when params is null', () {
      expect(Interpolator.interpolate('Hello!', null), 'Hello!');
    });
  });

  // ── TranslationMap ────────────────────────────────────────────────────────
  group('TranslationMap', () {
    final map = TranslationMap(
      languageCode: 'en',
      translations: {'hello': 'Hello', 'auth.login': 'Login'},
    );

    test('get returns value for existing key', () {
      expect(map.get('hello'), 'Hello');
      expect(map.get('auth.login'), 'Login');
    });

    test('get returns null for missing key',
        () => expect(map.get('missing'), isNull));

    test('has returns correct boolean', () {
      expect(map.has('hello'), isTrue);
      expect(map.has('nope'), isFalse);
    });
  });

  // ── TranslationLoader ─────────────────────────────────────────────────────
  group('TranslationLoader', () {
    test('loads and flattens JSON from bundle', () async {
      final loader = TranslationLoader(bundle: _FakeBundle());
      final map = await loader.load(
          languageCode: 'en', assetPath: 'assets/translations');
      expect(map.get('hello'), 'Hello');
      expect(map.get('auth.login'), 'Login');
    });

    test('returns empty map when file is missing', () async {
      final loader = TranslationLoader(bundle: _FakeBundle());
      final map = await loader.load(
          languageCode: 'xx', assetPath: 'assets/translations');
      expect(map.length, 0);
    });

    test('returns cached result on second call', () async {
      final loader = TranslationLoader(bundle: _FakeBundle());
      final first = await loader.load(
          languageCode: 'en', assetPath: 'assets/translations');
      final second = await loader.load(
          languageCode: 'en', assetPath: 'assets/translations');
      expect(identical(first, second), isTrue);
    });

    test('evict forces reload', () async {
      final loader = TranslationLoader(bundle: _FakeBundle());
      final first = await loader.load(
          languageCode: 'en', assetPath: 'assets/translations');
      loader.evict('en');
      final second = await loader.load(
          languageCode: 'en', assetPath: 'assets/translations');
      expect(identical(first, second), isFalse);
    });
  });

  // ── Translator ────────────────────────────────────────────────────────────
  group('Translator', () {
    late Translator translator;

    setUp(() {
      translator = Translator(
        config: BhashaConfig(
          supportedLocales: [enLocale, teLocale],
          fallbackLocale: enLocale,
          assetPath: 'assets/translations',
          logMissingKeys: false,
        ),
      );
      translator.setActive(TranslationMap(
        languageCode: 'te',
        translations: {'hello': 'హలో'},
      ));
      translator.setFallback(TranslationMap(
        languageCode: 'en',
        translations: {'hello': 'Hello', 'only_en': 'Only in English'},
      ));
    });

    test('returns active locale translation', () {
      expect(translator.translate('hello'), 'హలో');
    });

    test('falls back to fallback locale for missing key', () {
      expect(translator.translate('only_en'), 'Only in English');
    });

    test('returns key when missing everywhere (returnKey behavior)', () {
      expect(translator.translate('totally_missing'), 'totally_missing');
    });

    test('interpolates params', () {
      translator.setActive(TranslationMap(
        languageCode: 'en',
        translations: {'welcome': 'Welcome, {name}!'},
      ));
      expect(translator.translate('welcome', params: {'name': 'Ranganath Pavan'}),
          'Welcome, Ranganath Pavan!');
    });
  });

  // ── BhashaLocale ──────────────────────────────────────────────────────────
  group('BhashaLocale', () {
    test('assetKey without countryCode is just languageCode', () {
      expect(enLocale.assetKey, 'en');
    });

    test('assetKey with countryCode uses underscore separator', () {
      const loc = BhashaLocale(
        languageCode: 'en',
        countryCode: 'US',
        displayName: 'English (US)',
      );
      expect(loc.assetKey, 'en_US');
    });

    test('isRTL true for Arabic', () => expect(arLocale.isRTL, isTrue));
    test('isRTL false for English', () => expect(enLocale.isRTL, isFalse));

    test('equality based on languageCode and countryCode', () {
      const a = BhashaLocale(languageCode: 'en', displayName: 'English');
      const b = BhashaLocale(languageCode: 'en', displayName: 'Different name');
      expect(a, equals(b));
    });
  });

  // ── BhashaController ──────────────────────────────────────────────────────
  group('BhashaController', () {
    Future<BhashaController> buildController() => BhashaController.initialize(
          config: BhashaConfig(
            supportedLocales: [enLocale, teLocale],
            fallbackLocale: enLocale,
            assetPath: 'assets/translations',
            persistLocale: false,
            useDeviceLocale: false,
            logMissingKeys: false,
          ),
          storage: _NoOpStorage(),
          loader: TranslationLoader(bundle: _FakeBundle()),
        );

    test('initializes with fallback locale', () async {
      final ctrl = await buildController();
      expect(ctrl.currentLocale, enLocale);
    });

    test('translates key after initialization', () async {
      final ctrl = await buildController();
      expect(ctrl.translate('hello'), 'Hello');
    });

    test('setLocale switches translations', () async {
      final ctrl = await buildController();
      await ctrl.setLocale(teLocale);
      expect(ctrl.currentLocale, teLocale);
      expect(ctrl.translate('hello'), 'హలో');
    });

    test('setLocaleByCode works with string', () async {
      final ctrl = await buildController();
      await ctrl.setLocaleByCode('te');
      expect(ctrl.currentLocale, teLocale);
    });

    test('resetLocale reverts to fallback', () async {
      final ctrl = await buildController();
      await ctrl.setLocale(teLocale);
      await ctrl.resetLocale();
      expect(ctrl.currentLocale, enLocale);
    });

    test('translate interpolates params', () async {
      final ctrl = await buildController();
      expect(ctrl.translate('welcome', params: {'name': 'Ranganath Pavan'}),
          'Welcome, Ranganath Pavan!');
    });

    test('notifies listeners on locale change', () async {
      final ctrl = await buildController();
      var notified = false;
      ctrl.addListener(() => notified = true);
      await ctrl.setLocale(teLocale);
      expect(notified, isTrue);
    });
  });

  // ── String.tr() extension ─────────────────────────────────────────────────
  group('String.tr() extension', () {
    test('translates via singleton controller', () async {
      await BhashaController.initialize(
        config: BhashaConfig(
          supportedLocales: [enLocale],
          fallbackLocale: enLocale,
          assetPath: 'assets/translations',
          persistLocale: false,
          useDeviceLocale: false,
          logMissingKeys: false,
        ),
        storage: _NoOpStorage(),
        loader: TranslationLoader(bundle: _FakeBundle()),
      );
      expect('hello'.tr(), 'Hello');
    });
  });
}
