import 'dart:async';

import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../l10n/app_strings.dart';
import '../models/game_mode.dart';
import '../models/level.dart';
import '../theme/app_theme.dart';
import '../widgets/board_view.dart';
import '../widgets/hearts_row.dart';

/// The play surface. Hosts a [BoardView], tracks lives via [AppState], and shows
/// success / game-over overlays. Drives every mode via its [config]: the main
/// progression, the single-puzzle challenges (daily / weekly / special /
/// practice), and the shared-life runs (endless / time attack).
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.config});

  final GameConfig config;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int _timeAttackSeconds = 90;

  int _resetToken = 0;
  bool _showGrid = false;
  bool _won = false;
  bool _gameOver = false;
  late Level _level;

  // Run (endless / time attack) state.
  int _score = 0;
  int _runSeed = 0;
  int _runIndex = 0;
  bool _newBest = false;

  // Time-attack countdown.
  Timer? _timer;
  int _secondsLeft = 0;

  GameConfig get _config => widget.config;

  @override
  void initState() {
    super.initState();
    final app = AppScope.of(context, listen: false);
    app.resetLives(notify: false);
    _runSeed = DateTime.now().millisecondsSinceEpoch & 0x7fffffff;
    _level = _levelForCurrent();
    if (_config.isTimed) _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Level _levelForCurrent() {
    final app = AppScope.of(context, listen: false);
    final now = DateTime.now();
    return switch (_config.mode) {
      GameMode.progression => app.currentLevel,
      GameMode.daily => app.dailyLevel(now),
      GameMode.weekly => app.weeklyLevel(now),
      GameMode.special => app.specialLevel(now),
      GameMode.practice => app.levelForNumber(_config.fixedNumber ?? 1),
      GameMode.endless || GameMode.timeAttack => app.runLevel(_runSeed, _runIndex),
    };
  }

  void _startTimer() {
    _secondsLeft = _timeAttackSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) _endRun();
    });
  }

  void _restart() {
    final app = AppScope.of(context, listen: false);
    app.resetLives();
    app.feedback.tap();
    _timer?.cancel();
    setState(() {
      _won = false;
      _gameOver = false;
      _showGrid = false;
      _newBest = false;
      _score = 0;
      _runIndex = 0;
      _runSeed = DateTime.now().millisecondsSinceEpoch & 0x7fffffff;
      _level = _levelForCurrent();
      _resetToken++;
    });
    if (_config.isTimed) _startTimer();
  }

  void _onBlockedMove() {
    final app = AppScope.of(context, listen: false);
    final alive = app.loseLife();
    app.feedback.error();
    if (!alive) {
      if (_config.isRun) {
        _endRun();
      } else {
        setState(() => _gameOver = true);
      }
    }
  }

  Future<void> _onWin() async {
    final app = AppScope.of(context, listen: false);
    app.feedback.success();

    if (_config.isRun) {
      // Seamlessly advance to the next puzzle; keep lives and the clock.
      setState(() {
        _score++;
        _runIndex++;
        _level = _levelForCurrent();
        _resetToken++;
      });
      return;
    }

    setState(() => _won = true);
    switch (_config.mode) {
      case GameMode.daily:
        await app.completeChallengeToday(DateTime.now());
      case GameMode.weekly:
        await app.completeWeekly(DateTime.now());
      case GameMode.special:
        await app.completeSpecial(DateTime.now());
      case GameMode.progression:
        await app.completeLevel();
      case GameMode.practice:
      case GameMode.endless:
      case GameMode.timeAttack:
        break;
    }
  }

  Future<void> _endRun() async {
    _timer?.cancel();
    final app = AppScope.of(context, listen: false);
    app.feedback.error();
    final best = await app.recordRunScore(_config.mode, _score);
    if (!mounted) return;
    setState(() {
      _gameOver = true;
      _newBest = best;
    });
  }

  void _next() {
    if (_config.mode != GameMode.progression) {
      Navigator.of(context).pop();
      return;
    }
    final app = AppScope.of(context, listen: false);
    app.resetLives();
    setState(() {
      _won = false;
      _gameOver = false;
      _level = app.currentLevel;
      _resetToken++;
    });
  }

  String get _title {
    if (_config.title != null) return _config.title!;
    final t = AppStrings.of(context);
    return switch (_config.mode) {
      GameMode.progression => '${t.t('level')} ${_level.id}',
      GameMode.daily => t.t('daily_challenge'),
      GameMode.weekly => t.t('weekly_challenge'),
      GameMode.special => t.t('special_event'),
      GameMode.practice => '${t.t('level')} ${_config.fixedNumber ?? _level.id}',
      GameMode.endless => t.t('endless'),
      GameMode.timeAttack => t.t('time_attack'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final surfaces = AppSurfaces.of(context);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _TopBar(
                  lives: app.livesRemaining,
                  maxLives: app.progress.maxLives,
                  score: _config.isRun ? _score : null,
                  secondsLeft: _config.isTimed ? _secondsLeft : null,
                  onBack: () => Navigator.of(context).maybePop(),
                  onRestart: _restart,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          _title,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: surfaces.text,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _DifficultyChip(difficulty: _level.difficulty),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: BoardView(
                    level: _level,
                    active: !_won && !_gameOver,
                    resetToken: _resetToken,
                    showGrid: _showGrid,
                    onWin: _onWin,
                    onBlocked: _onBlockedMove,
                    onSlide: () =>
                        AppScope.of(context, listen: false).feedback.tap(),
                  ),
                ),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 20,
              child: FloatingActionButton(
                heroTag: 'grid',
                backgroundColor: _showGrid ? AppColors.accent : surfaces.card,
                foregroundColor: _showGrid ? Colors.white : AppColors.accent,
                elevation: 2,
                onPressed: (_won || _gameOver)
                    ? null
                    : () {
                        AppScope.of(context, listen: false).feedback.tap();
                        setState(() => _showGrid = !_showGrid);
                      },
                child: const Icon(Icons.tag_rounded),
              ),
            ),
            if (_won) _WinOverlay(config: _config, onNext: _next),
            if (_gameOver)
              _config.isRun
                  ? _RunOverOverlay(
                      mode: _config.mode,
                      score: _score,
                      best: _config.mode == GameMode.timeAttack
                          ? app.bestTimeAttack
                          : app.bestEndless,
                      newBest: _newBest,
                      onRetry: _restart,
                    )
                  : _GameOverOverlay(onRetry: _restart),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.lives,
    required this.maxLives,
    required this.onBack,
    required this.onRestart,
    this.score,
    this.secondsLeft,
  });

  final int lives;
  final int maxLives;
  final int? score;
  final int? secondsLeft;
  final VoidCallback onBack;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
          ),
          IconButton(
            onPressed: onRestart,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const Spacer(),
          if (secondsLeft != null) ...[
            _StatChip(
              icon: Icons.timer_outlined,
              label: '${secondsLeft}s',
              color: secondsLeft! <= 10 ? AppColors.heart : AppColors.accent,
            ),
            const SizedBox(width: 8),
          ],
          if (score != null) ...[
            _StatChip(
              icon: Icons.bolt_rounded,
              label: '$score',
              color: AppColors.streak,
            ),
            const SizedBox(width: 8),
          ],
          HeartsRow(lives: lives, maxLives: maxLives),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({required this.difficulty});
  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final color = switch (difficulty) {
      Difficulty.easy => AppColors.start,
      Difficulty.medium => AppColors.end,
      Difficulty.hard => AppColors.heart,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        AppStrings.of(context).t(difficulty.name),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _WinOverlay extends StatelessWidget {
  const _WinOverlay({required this.config, required this.onNext});
  final GameConfig config;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(context);
    final (title, message, label) = switch (config.mode) {
      GameMode.progression => (
        t.t('level_complete'),
        t.t('level_complete_msg'),
        t.t('next_level'),
      ),
      GameMode.daily => (
        t.t('challenge_complete'),
        t.t('daily_complete_msg'),
        t.t('done'),
      ),
      GameMode.weekly => (
        t.t('weekly_complete'),
        t.t('weekly_complete_msg'),
        t.t('done'),
      ),
      GameMode.special => (
        t.t('event_complete'),
        t.t('event_complete_msg'),
        t.t('done'),
      ),
      _ => (t.t('solved'), t.t('solved_msg'), t.t('done')),
    };
    return _OverlayScaffold(
      icon: Icons.check_circle_rounded,
      iconColor: AppColors.start,
      title: title,
      message: message,
      primaryLabel: label,
      onPrimary: onNext,
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(context);
    return _OverlayScaffold(
      icon: Icons.heart_broken_rounded,
      iconColor: AppColors.heart,
      title: t.t('out_of_lives'),
      message: t.t('out_of_lives_msg'),
      primaryLabel: t.t('retry'),
      onPrimary: onRetry,
    );
  }
}

class _RunOverOverlay extends StatelessWidget {
  const _RunOverOverlay({
    required this.mode,
    required this.score,
    required this.best,
    required this.newBest,
    required this.onRetry,
  });

  final GameMode mode;
  final int score;
  final int best;
  final bool newBest;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(context);
    final name = mode == GameMode.timeAttack ? t.t('time_up') : t.t('run_over');
    final cleared = score == 1
        ? t.p('cleared_one', {'n': score})
        : t.p('cleared_many', {'n': score});
    return _OverlayScaffold(
      icon: newBest ? Icons.emoji_events_rounded : Icons.flag_rounded,
      iconColor: newBest ? AppColors.streak : AppColors.accent,
      title: newBest ? t.t('new_best') : name,
      message: cleared + (newBest ? '' : t.p('best_suffix', {'n': best})),
      primaryLabel: t.t('play_again'),
      onPrimary: onRetry,
    );
  }
}

class _OverlayScaffold extends StatelessWidget {
  const _OverlayScaffold({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        tween: Tween(begin: 0, end: 1),
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.scale(scale: 0.94 + 0.06 * t, child: child),
        ),
        child: Container(
          color: Colors.black.withValues(alpha: 0.45),
          alignment: Alignment.center,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: surfaces.card,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: iconColor, size: 64),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: surfaces.text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: surfaces.subtle),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onPrimary,
                    child: Text(primaryLabel),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(AppStrings.of(context).t('back_home')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
