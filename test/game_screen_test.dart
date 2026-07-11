import 'dart:math' as math;

import 'package:arrow_trace/app/app_scope.dart';
import 'package:arrow_trace/app/app_state.dart';
import 'package:arrow_trace/models/app_settings.dart';
import 'package:arrow_trace/models/game_mode.dart';
import 'package:arrow_trace/models/player_progress.dart';
import 'package:arrow_trace/screens/challenge_screen.dart';
import 'package:arrow_trace/screens/collection_screen.dart';
import 'package:arrow_trace/screens/game_screen.dart';
import 'package:arrow_trace/services/storage_service.dart';
import 'package:arrow_trace/theme/app_theme.dart';
import 'package:arrow_trace/widgets/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _state({int currentLevel = 1}) async {
  SharedPreferences.setMockInitialValues({});
  final storage = await StorageService.create();
  return AppState(
    storage: storage,
    progress: PlayerProgress(currentLevel: currentLevel),
    settings: const AppSettings(),
  );
}

Widget _wrap(AppState app, Widget child) => AppScope(
  state: app,
  child: MaterialApp(theme: AppTheme.light(), home: child),
);

// Global centre of cell (c,r) inside the BoardView's rendered rect.
Offset _cell(Rect r, int cols, int rows, int c, int rr) {
  const pad = 18.0;
  final usableW = r.width - 2 * pad;
  final usableH = r.height - 2 * pad;
  final cell = math.min(usableW / cols, usableH / rows);
  final ox = r.left + pad + (usableW - cols * cell) / 2;
  final oy = r.top + pad + (usableH - rows * cell) / 2;
  return Offset(ox + (c + 0.5) * cell, oy + (rr + 0.5) * cell);
}

void main() {
  testWidgets('practice mode: solving level 1 shows the solved overlay', (tester) async {
    final app = await _state();
    await tester.pumpWidget(
      _wrap(app, const GameScreen(
        config: GameConfig(mode: GameMode.practice, fixedNumber: 1),
      )),
    );

    final rect = tester.getRect(find.byType(BoardView));
    // Level 1: 4×4 with a right arrow head at (3,1) and a down arrow head at (1,3).
    await tester.tapAt(_cell(rect, 4, 4, 3, 1));
    await tester.pumpAndSettle();
    await tester.tapAt(_cell(rect, 4, 4, 1, 3));
    await tester.pumpAndSettle();

    expect(find.text('Solved!'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('time attack shows a countdown that ticks', (tester) async {
    final app = await _state();
    await tester.pumpWidget(
      _wrap(app, const GameScreen(config: GameConfig(mode: GameMode.timeAttack))),
    );
    await tester.pump();
    expect(find.text('90s'), findsOneWidget); // score chip + timer chip present

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('89s'), findsOneWidget);
  });

  testWidgets('challenge screen lists every challenge type', (tester) async {
    final app = await _state();
    await tester.pumpWidget(_wrap(app, const ChallengeScreen()));
    await tester.pump();

    expect(find.text('Daily Challenge'), findsOneWidget);
    expect(find.text('Weekly Challenge'), findsOneWidget);
    expect(find.text('Special Event'), findsOneWidget);
    expect(find.text('Endless'), findsOneWidget);
    expect(find.text('Time Attack'), findsOneWidget);
  });

  testWidgets('collection shows an endless ladder with the current level marked', (tester) async {
    final app = await _state(currentLevel: 5);
    await tester.pumpWidget(_wrap(app, const CollectionScreen()));
    await tester.pump();

    expect(find.text('Level 5'), findsOneWidget); // current
    expect(find.text('Level 1'), findsOneWidget); // cleared
    // Ladder extends well beyond the 3 authored levels (title + nav = 2 labels).
    expect(find.text('Collection'), findsNWidgets(2));
  });
}
