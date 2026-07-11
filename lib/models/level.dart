import 'arrow_line.dart';

enum Difficulty { easy, medium, hard }

extension DifficultyLabel on Difficulty {
  String get label => switch (this) {
    Difficulty.easy => 'Easy',
    Difficulty.medium => 'Medium',
    Difficulty.hard => 'Hard',
  };
}

/// A single "Arrows" puzzle: a [cols] × [rows] grid holding a knot of
/// interlocking [ArrowLine]s. The player taps arrows to slide them off; the
/// level is solved when no lines remain.
class Level {
  const Level({
    required this.id,
    required this.cols,
    required this.rows,
    required this.lines,
    this.difficulty = Difficulty.easy,
  }) : assert(lines.length >= 1, 'A level needs at least one line');

  final int id;
  final int cols;
  final int rows;
  final List<ArrowLine> lines;
  final Difficulty difficulty;
}
