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
        en.setupTimeout('http://localhost:2123'),
        contains('http://localhost:2123'),
      );
      expect(
        pt.setupRefused('http://10.0.2.2:2123'),
        contains('http://10.0.2.2:2123'),
      );
      expect(pt.onboardingPageSemantics(2, 3), 'Página 2 de 3');
      expect(pt.useWorkspace('ws_teste'), contains('ws_teste'));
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
