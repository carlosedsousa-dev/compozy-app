import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:compozy_app/core/i18n/app_strings.dart';

final RegExp _placeholderPattern = RegExp(r'\{(\w+)\}');

Set<String> _placeholders(String value) =>
    _placeholderPattern.allMatches(value).map((match) => match.group(1)!).toSet();

void main() {
  group('AppStrings table', () {
    test('has a substantial key list', () {
      expect(AppStringKey.values.length, greaterThanOrEqualTo(90));
    });

    test('every key resolves to a non-empty value in both locales', () {
      const en = AppStringsEn();
      const pt = AppStringsPtBr();

      for (final key in AppStringKey.values) {
        expect(
          en.resolve(key).trim(),
          isNotEmpty,
          reason: 'Missing English value for ${key.name}',
        );
        expect(
          pt.resolve(key).trim(),
          isNotEmpty,
          reason: 'Missing pt-BR value for ${key.name}',
        );
      }
    });

    test('every key declares the same placeholders in both locales', () {
      const en = AppStringsEn();
      const pt = AppStringsPtBr();

      for (final key in AppStringKey.values) {
        expect(
          _placeholders(pt.resolve(key)),
          equals(_placeholders(en.resolve(key))),
          reason: 'Placeholder mismatch for ${key.name}',
        );
      }
    });

    test('parameterized getters interpolate values', () {
      const en = AppStringsEn();
      const pt = AppStringsPtBr();

      expect(
        en.setupTimeout('http://daemon.example:2123'),
        contains('http://daemon.example:2123'),
      );
      expect(
        pt.setupRefused('http://daemon.example:2123'),
        contains('http://daemon.example:2123'),
      );
      expect(pt.onboardingGuideStep3Body, contains('token'));
      expect(pt.useWorkspace('ws_teste'), contains('ws_teste'));
    });

    test('no locale exposes local host or emulator guidance', () {
      const tables = <AppStrings>[AppStringsEn(), AppStringsPtBr()];
      const forbidden = <String>[
        'localhost',
        '10.0.2.2',
        '127.0.0.1',
        'emulator',
        'emulador',
        'continue offline',
        'continuar offline',
      ];

      for (final table in tables) {
        for (final key in AppStringKey.values) {
          final value = table.resolve(key).toLowerCase();
          for (final word in forbidden) {
            expect(
              value.contains(word),
              isFalse,
              reason: 'AppStringKey.${key.name} must not mention "$word": '
                  '"${table.resolve(key)}"',
            );
          }
        }
      }
    });

    test('delegate loads the locale implementation', () async {
      const delegate = AppStringsDelegate();

      expect(delegate.isSupported(const Locale('en')), isTrue);
      expect(delegate.isSupported(const Locale('pt', 'BR')), isTrue);
      expect(delegate.isSupported(const Locale('es')), isFalse);

      expect(await delegate.load(const Locale('pt', 'BR')), isA<AppStringsPtBr>());
      expect(await delegate.load(const Locale('en')), isA<AppStringsEn>());
    });
  });

  group('locale resolution matrix', () {
    final cases = <Locale, Locale>{
      const Locale('pt', 'BR'): const Locale('pt', 'BR'),
      const Locale('pt', 'PT'): const Locale('pt', 'BR'),
      const Locale('pt'): const Locale('pt', 'BR'),
      const Locale('en', 'US'): const Locale('en'),
      const Locale('es', 'ES'): const Locale('en'),
      const Locale('fr'): const Locale('en'),
    };

    cases.forEach((platform, expected) {
      test('${platform.toLanguageTag()} -> ${expected.toLanguageTag()}', () {
        expect(resolveAppLocale(platform), equals(expected));
      });
    });

    test('null platform locale falls back to English', () {
      expect(resolveAppLocale(null), const Locale('en'));
    });
  });

  group('stored override', () {
    test('null or empty keeps following the system', () {
      expect(appLocaleOverride(null), isNull);
      expect(appLocaleOverride(''), isNull);
      expect(appLocaleOverride('   '), isNull);
    });

    test('supported codes map to concrete locales', () {
      expect(appLocaleOverride('pt'), const Locale('pt', 'BR'));
      expect(appLocaleOverride('en'), const Locale('en'));
    });
  });
}
