import 'package:arrow_trace/app/app_state.dart';
import 'package:arrow_trace/models/app_settings.dart';
import 'package:arrow_trace/models/game_mode.dart';
import 'package:arrow_trace/models/player_progress.dart';
import 'package:arrow_trace/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _newState({PlayerProgress? progress}) async {
  SharedPreferences.setMockInitialValues({});
  final storage = await StorageService.create();
  return AppState(
    storage: storage,
    progress: progress ?? PlayerProgress(),
    settings: const AppSettings(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('challenge levels', () {
    test('daily is date-seeded and independent of progression level', () async {
      final a = await _newState(progress: PlayerProgress(currentLevel: 1));
      final b = await _newState(progress: PlayerProgress(currentLevel: 87));
      final d = DateTime(2026, 7, 12);
      // Same date → identical puzzle regardless of the player's progress.
      expect(a.dailyLevel(d).lines.length, b.dailyLevel(d).lines.length);
      // A different day → (almost surely) a different puzzle.
      final other = a.dailyLevel(DateTime(2026, 7, 13));
      final same = a.dailyLevel(d);
      expect(
        other.lines.map((l) => l.path).toList().toString() ==
            same.lines.map((l) => l.path).toList().toString(),
        isFalse,
      );
    });

    test('weekly is stable within a week and shifts across weeks', () async {
      final s = await _newState();
      final mon = DateTime(2026, 7, 6); // a Monday
      final sameWeek = DateTime(2026, 7, 9); // Thursday same week
      final nextWeek = DateTime(2026, 7, 13);
      String sig(l) => l.lines.map((x) => x.path).toList().toString();
      expect(sig(s.weeklyLevel(mon)), sig(s.weeklyLevel(sameWeek)));
      expect(sig(s.weeklyLevel(mon)) == sig(s.weeklyLevel(nextWeek)), isFalse);
    });

    test('endless run levels grow in complexity with the index', () async {
      final s = await _newState();
      final early = s.runLevel(123, 0);
      final later = s.runLevel(123, 8);
      expect(later.cols * later.rows, greaterThanOrEqualTo(early.cols * early.rows));
    });
  });

  group('completion + best scores persist', () {
    test('weekly and special completion is tracked per week', () async {
      final s = await _newState();
      final now = DateTime(2026, 7, 12);
      expect(s.isWeeklyDone(now), isFalse);
      await s.completeWeekly(now);
      expect(s.isWeeklyDone(now), isTrue);
      expect(s.isWeeklyDone(DateTime(2026, 7, 20)), isFalse); // next week

      expect(s.isSpecialDone(now), isFalse);
      await s.completeSpecial(now);
      expect(s.isSpecialDone(now), isTrue);
    });

    test('run best only rises and survives a reload', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.create();
      final progress = PlayerProgress();
      final s = AppState(
        storage: storage,
        progress: progress,
        settings: const AppSettings(),
      );

      expect(await s.recordRunScore(GameMode.endless, 5), isTrue);
      expect(await s.recordRunScore(GameMode.endless, 3), isFalse); // lower
      expect(s.bestEndless, 5);
      await s.recordRunScore(GameMode.timeAttack, 9);

      // Reload from storage → best scores are persisted.
      final reloaded = storage.loadProgress();
      expect(reloaded.bestEndless, 5);
      expect(reloaded.bestTimeAttack, 9);
    });
  });

  group('GameConfig', () {
    test('mode flags classify each mode correctly', () {
      expect(const GameConfig(mode: GameMode.endless).isRun, isTrue);
      expect(const GameConfig(mode: GameMode.timeAttack).isTimed, isTrue);
      expect(const GameConfig(mode: GameMode.daily).isSinglePuzzle, isTrue);
      expect(const GameConfig.progression().advancesProgress, isTrue);
      expect(const GameConfig(mode: GameMode.practice).advancesProgress, isFalse);
    });
  });
}
