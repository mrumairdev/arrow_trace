import 'package:arrow_trace/data/levels.dart';
import 'package:arrow_trace/game/arrow_board.dart';
import 'package:arrow_trace/game/level_generator.dart';
import 'package:arrow_trace/models/arrow_line.dart';
import 'package:arrow_trace/models/level.dart';
import 'package:flutter_test/flutter_test.dart';

/// Greedy solver. Removability is monotone — threading a line off only frees
/// cells, never blocking another — so repeatedly removing any currently-clear
/// line solves the puzzle iff it is solvable.
bool isSolvable(Level level) {
  final board = ArrowBoard.fromLevel(level);
  var guard = level.lines.length + 5;
  while (!board.isSolved && guard-- > 0) {
    ArrowLine? removable;
    for (final l in board.lines) {
      if (board.canSlide(l)) {
        removable = l;
        break;
      }
    }
    if (removable == null) return false;
    board.tap(removable.id);
  }
  return board.isSolved;
}

/// Structural defects: out-of-bounds, disconnected paths, self-intersecting
/// lines, or two lines sharing a cell. Returns null when clean.
String? levelDefect(Level level) {
  final seen = <Cell, int>{};
  for (final l in level.lines) {
    final own = <Cell>{};
    for (var i = 0; i < l.path.length; i++) {
      final c = l.path[i];
      if (!c.inBounds(level.cols, level.rows)) {
        return 'line ${l.id} cell $c out of bounds';
      }
      if (!own.add(c)) return 'line ${l.id} self-intersects at $c';
      if (i > 0) {
        final p = l.path[i - 1];
        final adj = (p.col - c.col).abs() + (p.row - c.row).abs();
        if (adj != 1) return 'line ${l.id} disconnected between $p and $c';
      }
      if (seen.containsKey(c)) {
        return 'lines ${seen[c]} & ${l.id} overlap at $c';
      }
      seen[c] = l.id;
    }
  }
  return null;
}

void main() {
  group('hand-authored teaching levels', () {
    for (final level in kLevels) {
      test('level ${level.id} is clean and solvable', () {
        expect(levelDefect(level), isNull);
        expect(isSolvable(level), isTrue);
      });
    }
  });

  group('procedural generator', () {
    test('every generated level is clean and solvable across the ramp', () {
      // Sample level numbers across the whole difficulty curve.
      for (final number in [1, 3, 6, 10, 20, 40, 80, 150, 300]) {
        for (var offset = 0; offset < 40; offset++) {
          final seed = number * 1000 + offset;
          final level = generateLevel(seed: seed, number: number);
          expect(levelDefect(level), isNull,
              reason: 'defect at number $number seed $seed');
          expect(isSolvable(level), isTrue,
              reason: 'unsolvable at number $number seed $seed');
        }
      }
    });

    test('complexity ramps with the level number', () {
      final early = specForNumber(2);
      final mid = specForNumber(30);
      final late = specForNumber(120);
      expect(mid.lineCount, greaterThan(early.lineCount));
      expect(late.lineCount, greaterThanOrEqualTo(mid.lineCount));
      expect(late.maxLen, greaterThan(early.maxLen));
      expect(late.rows * late.cols, greaterThan(early.rows * early.cols));
    });

    test('generation is deterministic for a given seed', () {
      final a = generateLevel(seed: 42, number: 50);
      final b = generateLevel(seed: 42, number: 50);
      expect(a.lines.length, b.lines.length);
      for (var i = 0; i < a.lines.length; i++) {
        expect(a.lines[i].path, b.lines[i].path);
      }
    });
  });
}
