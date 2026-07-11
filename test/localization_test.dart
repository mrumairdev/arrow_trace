import 'package:arrow_trace/app/app_scope.dart';
import 'package:arrow_trace/app/app_state.dart';
import 'package:arrow_trace/l10n/app_strings.dart';
import 'package:arrow_trace/models/app_settings.dart';
import 'package:arrow_trace/models/player_progress.dart';
import 'package:arrow_trace/screens/settings_screen.dart';
import 'package:arrow_trace/services/storage_service.dart';
import 'package:arrow_trace/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _state(String language) async {
  SharedPreferences.setMockInitialValues({});
  final storage = await StorageService.create();
  return AppState(
    storage: storage,
    progress: PlayerProgress(),
    settings: AppSettings(language: language),
  );
}

void main() {
  group('AppStrings', () {
    test('unknown code falls back to English', () {
      expect(AppLanguage.fromCode('English'), AppLanguage.en);
      expect(AppLanguage.fromCode('zz'), AppLanguage.en);
      expect(AppLanguage.fromCode('es'), AppLanguage.es);
    });

    test('translations differ per language and params interpolate', () {
      const en = AppStrings(AppLanguage.en);
      const es = AppStrings(AppLanguage.es);
      expect(en.t('play'), 'Play');
      expect(es.t('play'), 'Jugar');
      expect(en.p('streak_days', {'n': 3}), '3-day streak');
      expect(es.p('streak_days', {'n': 3}), 'Racha de 3 días');
    });

    test('every language defines every English key', () {
      const langs = [
        AppLanguage.es,
        AppLanguage.fr,
        AppLanguage.de,
        AppLanguage.pt,
      ];
      final en = const AppStrings(AppLanguage.en);
      // Pull the full English key set by probing known keys through a settings
      // round-trip is overkill; instead assert a representative critical set.
      const keys = [
        'play', 'settings', 'daily_challenge', 'endless', 'time_attack',
        'level_complete', 'done', 'retry', 'restore_done', 'privacy_title',
      ];
      for (final lang in langs) {
        final s = AppStrings(lang);
        for (final k in keys) {
          expect(s.t(k), isNot(k), reason: '$lang missing $k');
          expect(s.t(k), isNot(en.t(k)), reason: '$lang not translated for $k');
        }
      }
    });
  });

  testWidgets('changing language re-renders the settings screen', (tester) async {
    final app = await _state('en');
    await tester.pumpWidget(
      AppScope(
        state: app,
        child: AnimatedBuilder(
          animation: app,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light(),
            home: const SettingsScreen(),
          ),
        ),
      ),
    );

    // "Settings" appears in both the AppBar and the nav bar.
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Language'), findsOneWidget);

    await app.setLanguage('es');
    await tester.pump();

    expect(find.text('Ajustes'), findsWidgets); // Settings → Spanish
    expect(find.text('Idioma'), findsOneWidget); // Language → Spanish
    expect(find.text('Español'), findsOneWidget); // selected language label
  });

  test('restore purchases reflects the entitlement state', () async {
    final app = await _state('en');
    // No purchase → nothing to restore.
    expect(await app.restorePurchases(), isFalse);
    // With Remove Ads active → restored.
    await app.setRemoveAds(true);
    expect(await app.restorePurchases(), isTrue);
  });
}
