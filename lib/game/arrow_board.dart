import '../models/arrow_line.dart';
import '../models/level.dart';

/// Outcome of tapping a line.
enum SlideOutcome { moved, blocked }

class SlideResult {
  const SlideResult(this.outcome, {this.line});
  final SlideOutcome outcome;

  /// The line that was tapped (null if the tap hit no line).
  final ArrowLine? line;

  bool get moved => outcome == SlideOutcome.moved;
  bool get blocked => outcome == SlideOutcome.blocked;
}

/// Mutable puzzle state built from a [Level]. Pure game logic — no Flutter — so
/// it can be exercised in unit tests. The [ArrowBoard] tracks which cells are
/// occupied, resolves taps into slide/blocked outcomes, and reports the win.
class ArrowBoard {
  ArrowBoard(this.cols, this.rows, List<ArrowLine> lines)
    : _lines = {for (final l in lines) l.id: l} {
    _rebuildIndex();
  }

  factory ArrowBoard.fromLevel(Level level) =>
      ArrowBoard(level.cols, level.rows, level.lines);

  final int cols;
  final int rows;
  final Map<int, ArrowLine> _lines;

  /// cell → id of the line occupying it. Rebuilt whenever a line is removed.
  final Map<Cell, int> _occupancy = {};

  void _rebuildIndex() {
    _occupancy.clear();
    for (final line in _lines.values) {
      for (final c in line.cells) {
        _occupancy[c] = line.id;
      }
    }
  }

  Iterable<ArrowLine> get lines => _lines.values;
  int get remaining => _lines.length;
  bool get isSolved => _lines.isEmpty;

  ArrowLine? lineById(int id) => _lines[id];

  /// The line occupying [cell], or null. Used for tap hit-testing.
  ArrowLine? lineAt(Cell cell) {
    final id = _occupancy[cell];
    return id == null ? null : _lines[id];
  }

  /// True if [line] can currently slide off: every cell in its forward corridor
  /// is empty (owned by no other line).
  bool canSlide(ArrowLine line) {
    for (final c in line.corridorCells(cols, rows)) {
      final owner = _occupancy[c];
      if (owner != null && owner != line.id) return false;
    }
    return true;
  }

  /// Attempt to slide the line with [id]. On success the line is removed.
  SlideResult tap(int id) {
    final line = _lines[id];
    if (line == null) return const SlideResult(SlideOutcome.blocked);
    if (!canSlide(line)) return SlideResult(SlideOutcome.blocked, line: line);
    _lines.remove(id);
    _rebuildIndex();
    return SlideResult(SlideOutcome.moved, line: line);
  }
}
