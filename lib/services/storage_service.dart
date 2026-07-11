import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/player_progress.dart';

/// Thin persistence layer over [SharedPreferences]. Progress and settings are
/// each stored as a single JSON string under a stable key.
class StorageService {
  StorageService(this._prefs);

  static const _kProgress = 'arrow_trace.progress.v1';
  static const _kSettings = 'arrow_trace.settings.v1';

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  PlayerProgress loadProgress() {
    final raw = _prefs.getString(_kProgress);
    if (raw == null) return PlayerProgress();
    try {
      return PlayerProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return PlayerProgress();
    }
  }

  Future<void> saveProgress(PlayerProgress progress) =>
      _prefs.setString(_kProgress, jsonEncode(progress.toJson()));

  AppSettings loadSettings() {
    final raw = _prefs.getString(_kSettings);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) =>
      _prefs.setString(_kSettings, jsonEncode(settings.toJson()));
}
