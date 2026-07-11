/// The different ways the play surface (`GameScreen`) can run.
enum GameMode {
  /// Main progression: advance the level counter on each win.
  progression,

  /// A single date-seeded daily puzzle; completing it updates the streak.
  daily,

  /// A single week-seeded puzzle, larger and harder.
  weekly,

  /// A single seeded themed/limited-time event puzzle.
  special,

  /// Replay a specific level from the Collection; no progression change.
  practice,

  /// Endless run of scaling puzzles on a shared pool of lives; score = cleared.
  endless,

  /// Timed run: clear as many as possible before the clock runs out.
  timeAttack,
}

/// Immutable description of a play session handed to `GameScreen`.
class GameConfig {
  const GameConfig({required this.mode, this.fixedNumber, this.title});

  final GameMode mode;

  /// The level number / seed for single-puzzle modes (daily/weekly/special/
  /// practice). Ignored by progression and run modes.
  final int? fixedNumber;

  /// Optional header override.
  final String? title;

  const GameConfig.progression() : mode = GameMode.progression, fixedNumber = null, title = null;

  /// Runs (endless / time attack) share one life pool and accumulate a score.
  bool get isRun => mode == GameMode.endless || mode == GameMode.timeAttack;

  /// Single self-contained puzzles that just pop when solved.
  bool get isSinglePuzzle =>
      mode == GameMode.daily ||
      mode == GameMode.weekly ||
      mode == GameMode.special ||
      mode == GameMode.practice;

  bool get advancesProgress => mode == GameMode.progression;

  bool get isTimed => mode == GameMode.timeAttack;
}
