import 'package:arrow_trace/app/app_scope.dart';
import 'package:arrow_trace/app/app_state.dart';
import 'package:arrow_trace/models/app_settings.dart';
import 'package:arrow_trace/models/player_progress.dart';
import 'package:arrow_trace/screens/home_screen.dart';
import 'package:arrow_trace/services/storage_service.dart';
import 'package:arrow_trace/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Home screen renders level and Play button', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final app = AppState(
      storage: storage,
      progress: PlayerProgress(currentLevel: 3, streak: 2),
      settings: const AppSettings(),
    );

    await tester.pumpWidget(
      AppScope(
        state: app,
        child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
      ),
    );

    expect(find.text('Play'), findsWidgets);
    expect(find.text('3'), findsOneWidget); // current level
    expect(find.text('Arrows'), findsOneWidget);
  });
}
