/// Persisted player state: level progression, hearts, challenge streak, and
/// per-challenge-type completion + best scores.
///
/// Daily challenge days are stored date-only (midnight local) so streak math
/// never trips over time-of-day. Weekly / special completions are stored as
/// stable string keys (see [AppState]).
class PlayerProgress {
  PlayerProgress({
    this.currentLevel = 1,
    this.maxLives = 3,
    this.streak = 0,
    Set<DateTime>? completedChallengeDays,
    this.lastChallengeDate,
    Set<String>? completedWeeks,
    Set<String>? completedSpecials,
    this.bestEndless = 0,
    this.bestTimeAttack = 0,
  }) : completedChallengeDays = completedChallengeDays ?? <DateTime>{},
       completedWeeks = completedWeeks ?? <String>{},
       completedSpecials = completedSpecials ?? <String>{};

  int currentLevel;
  int maxLives;
  int streak;
  final Set<DateTime> completedChallengeDays;
  DateTime? lastChallengeDate;

  /// ISO-week keys (e.g. "2026-W28") of completed weekly challenges.
  final Set<String> completedWeeks;

  /// Keys of completed special/event challenges.
  final Set<String> completedSpecials;

  /// Best run results (levels cleared) for the endless and time-attack modes.
  int bestEndless;
  int bestTimeAttack;

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool isChallengeDone(DateTime day) =>
      completedChallengeDays.contains(dateOnly(day));

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    final days = (json['completedChallengeDays'] as List<dynamic>? ?? [])
        .map((e) => dateOnly(DateTime.parse(e as String)))
        .toSet();
    final last = json['lastChallengeDate'] as String?;
    return PlayerProgress(
      currentLevel: json['currentLevel'] as int? ?? 1,
      maxLives: json['maxLives'] as int? ?? 3,
      streak: json['streak'] as int? ?? 0,
      completedChallengeDays: days,
      lastChallengeDate: last == null ? null : dateOnly(DateTime.parse(last)),
      completedWeeks: (json['completedWeeks'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toSet(),
      completedSpecials: (json['completedSpecials'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toSet(),
      bestEndless: json['bestEndless'] as int? ?? 0,
      bestTimeAttack: json['bestTimeAttack'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'currentLevel': currentLevel,
    'maxLives': maxLives,
    'streak': streak,
    'completedChallengeDays': completedChallengeDays
        .map((d) => d.toIso8601String())
        .toList(),
    'lastChallengeDate': lastChallengeDate?.toIso8601String(),
    'completedWeeks': completedWeeks.toList(),
    'completedSpecials': completedSpecials.toList(),
    'bestEndless': bestEndless,
    'bestTimeAttack': bestTimeAttack,
  };
}
