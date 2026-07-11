import 'package:flutter/foundation.dart';

import '../data/levels.dart';
import '../game/level_generator.dart';
import '../models/app_settings.dart';
import '../models/game_mode.dart';
import '../models/level.dart';
import '../models/player_progress.dart';
import '../services/feedback_service.dart';
import '../services/storage_service.dart';

/// App-wide mutable state. Every mutation calls [notifyListeners] and persists
/// through [StorageService]. Exposed to the tree via `AppScope`.
class AppState extends ChangeNotifier {
  AppState({
    required this._storage,
    required this._progress,
    required this._settings,
  }) {
    feedback = FeedbackService(
      soundsEnabled: () => _settings.sounds,
      vibrationsEnabled: () => _settings.vibrations,
    );
  }

  final StorageService _storage;
  final PlayerProgress _progress;
  AppSettings _settings;
  late final FeedbackService feedback;

  PlayerProgress get progress => _progress;
  AppSettings get settings => _settings;
  List<Level> get levels => kLevels;

  int get livesRemaining => _lives;
  int _lives = 3;

  // --- Level access -------------------------------------------------------

  int get currentLevelNumber => _progress.currentLevel;

  /// Authored levels for the first [kLevels] numbers; beyond that, an endless
  /// run of procedurally generated levels whose complexity scales with the level
  /// number (deterministic + guaranteed-solvable, seeded by the number).
  Level levelForNumber(int number) {
    if (number >= 1 && number <= kLevels.length) return kLevels[number - 1];
    return generateLevel(seed: number, number: number);
  }

  Level get currentLevel => levelForNumber(_progress.currentLevel);

  // --- Lives --------------------------------------------------------------

  void resetLives({bool notify = true}) {
    _lives = _progress.maxLives;
    if (notify) notifyListeners();
  }

  /// Returns true if the player still has lives left after losing one.
  bool loseLife() {
    if (_lives > 0) _lives--;
    notifyListeners();
    return _lives > 0;
  }

  // --- Progression --------------------------------------------------------

  Future<void> completeLevel() async {
    _progress.currentLevel += 1;
    await _persistProgress();
  }

  // --- Challenge / streak -------------------------------------------------

  /// Marks today's challenge complete and recomputes the streak. No-op if it
  /// was already completed today. Returns true if it changed anything.
  Future<bool> completeChallengeToday(DateTime now) async {
    final today = PlayerProgress.dateOnly(now);
    if (_progress.completedChallengeDays.contains(today)) return false;

    _progress.completedChallengeDays.add(today);
    _progress.streak = computeStreak(
      previousStreak: _progress.streak,
      lastCompleted: _progress.lastChallengeDate,
      today: today,
    );
    _progress.lastChallengeDate = today;
    await _persistProgress();
    return true;
  }

  /// Pure streak rule: consecutive-day completions increment; a gap resets to 1.
  static int computeStreak({
    required int previousStreak,
    required DateTime? lastCompleted,
    required DateTime today,
  }) {
    if (lastCompleted == null) return 1;
    final diff = today.difference(lastCompleted).inDays;
    if (diff == 0) return previousStreak == 0 ? 1 : previousStreak;
    if (diff == 1) return previousStreak + 1;
    return 1; // missed one or more days
  }

  // --- Challenge seeds & levels ------------------------------------------

  /// Monday of [d]'s week — a stable per-week key/seed anchor.
  static DateTime weekStart(DateTime d) {
    final date = PlayerProgress.dateOnly(d);
    return date.subtract(Duration(days: date.weekday - 1));
  }

  static int _ymd(DateTime d) => d.year * 10000 + d.month * 100 + d.day;
  static String _key(String prefix, DateTime d) =>
      '$prefix${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String weekKey(DateTime now) => _key('W', weekStart(now));
  static String specialKey(DateTime now) => _key('S', weekStart(now));

  /// Date-seeded daily puzzle (medium). Independent of progression.
  Level dailyLevel(DateTime now) =>
      generateLevel(seed: _ymd(now) * 7 + 1, spec: specForNumber(14));

  /// Week-seeded weekly puzzle — larger and harder than the daily.
  Level weeklyLevel(DateTime now) =>
      generateLevel(seed: _ymd(weekStart(now)) * 3 + 2, spec: specForNumber(38));

  /// The current rotating special/event puzzle (hard, refreshes weekly).
  Level specialLevel(DateTime now) =>
      generateLevel(seed: _ymd(weekStart(now)) + 500003, spec: specForNumber(60));

  /// The [index]-th puzzle of an endless / time-attack run seeded by [runSeed];
  /// difficulty grows as the run goes on.
  Level runLevel(int runSeed, int index) => generateLevel(
    seed: runSeed + index * 131 + 17,
    spec: specForNumber(6 + index * 2),
  );

  bool isWeeklyDone(DateTime now) =>
      _progress.completedWeeks.contains(weekKey(now));
  bool isSpecialDone(DateTime now) =>
      _progress.completedSpecials.contains(specialKey(now));

  Future<void> completeWeekly(DateTime now) async {
    if (_progress.completedWeeks.add(weekKey(now))) await _persistProgress();
  }

  Future<void> completeSpecial(DateTime now) async {
    if (_progress.completedSpecials.add(specialKey(now))) {
      await _persistProgress();
    }
  }

  int get bestEndless => _progress.bestEndless;
  int get bestTimeAttack => _progress.bestTimeAttack;

  /// Records a run result, keeping the best. Returns true if it was a new best.
  Future<bool> recordRunScore(GameMode mode, int score) async {
    final isBest = mode == GameMode.timeAttack
        ? score > _progress.bestTimeAttack
        : score > _progress.bestEndless;
    if (!isBest) return false;
    if (mode == GameMode.timeAttack) {
      _progress.bestTimeAttack = score;
    } else {
      _progress.bestEndless = score;
    }
    await _persistProgress();
    return true;
  }

  // --- Settings toggles ---------------------------------------------------

  Future<void> _updateSettings(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> setVibrations(bool v) =>
      _updateSettings(_settings.copyWith(vibrations: v));
  Future<void> setSounds(bool v) =>
      _updateSettings(_settings.copyWith(sounds: v));
  Future<void> setDarkMode(bool v) =>
      _updateSettings(_settings.copyWith(darkMode: v));
  Future<void> setAccountConnected(bool v) =>
      _updateSettings(_settings.copyWith(accountConnected: v));
  Future<void> setRemoveAds(bool v) =>
      _updateSettings(_settings.copyWith(removeAds: v));
  Future<void> setLanguage(String v) =>
      _updateSettings(_settings.copyWith(language: v));

  /// Restores previously-purchased entitlements. This build has no store
  /// backend, so the only entitlement is Remove Ads, persisted in settings —
  /// returns true if an active entitlement was (re)applied.
  Future<bool> restorePurchases() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (_settings.removeAds) {
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> _persistProgress() async {
    notifyListeners();
    await _storage.saveProgress(_progress);
  }

  @override
  void dispose() {
    feedback.dispose();
    super.dispose();
  }
}
