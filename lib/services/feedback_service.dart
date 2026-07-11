import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Plays haptics + short sound effects, each gated by a live settings getter so
/// toggling Sounds/Vibrations takes effect immediately without re-wiring.
class FeedbackService {
  FeedbackService({
    required this.soundsEnabled,
    required this.vibrationsEnabled,
  });

  /// Callbacks so the service always reflects the current settings.
  final bool Function() soundsEnabled;
  final bool Function() vibrationsEnabled;

  // Created lazily on first sound so constructing the service (and the app
  // state) never spins up the audio plugin — important for headless tests.
  AudioPlayer? _player;

  AudioPlayer get _audio =>
      _player ??= AudioPlayer(playerId: 'arrow_trace_sfx')
        ..setReleaseMode(ReleaseMode.stop);

  Future<void> _play(String asset) async {
    if (!soundsEnabled()) return;
    try {
      await _audio.stop();
      await _audio.play(AssetSource(asset), volume: 0.9);
    } catch (_) {
      // Audio is best-effort; never let SFX failures break gameplay.
    }
  }

  Future<void> success() async {
    if (vibrationsEnabled()) HapticFeedback.mediumImpact();
    await _play('sfx/success.wav');
  }

  Future<void> error() async {
    if (vibrationsEnabled()) HapticFeedback.heavyImpact();
    await _play('sfx/error.wav');
  }

  Future<void> tap() async {
    if (vibrationsEnabled()) HapticFeedback.selectionClick();
    await _play('sfx/tap.wav');
  }

  void dispose() => _player?.dispose();
}
