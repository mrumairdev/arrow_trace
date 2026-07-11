import 'dart:math';

import '../models/arrow_line.dart';
import '../models/direction.dart';
import '../models/level.dart';

/// Board + line parameters for one level.
class LevelSpec {
  const LevelSpec({
    required this.cols,
    required this.rows,
    required this.lineCount,
    required this.minLen,
    required this.maxLen,
    required this.difficulty,
  });

  final int cols;
  final int rows;
  final int lineCount;
  final int minLen; // min cells per line (incl. head)
  final int maxLen; // max cells per line
  final Difficulty difficulty;
}

int _clamp(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

/// Maps a level number to a spec, ramping board size, line count and line
/// length (more 90° bends) so the puzzle grows steadily more intricate.
LevelSpec specForNumber(int number) {
  final t = number - 1; // 0-based
  final cols = _clamp(4 + t ~/ 7, 4, 8);
  final rows = _clamp(5 + t ~/ 5, 5, 11);
  final lineCount = _clamp(3 + t ~/ 2, 3, 22);
  final minLen = _clamp(2 + t ~/ 10, 2, 5);
  final maxLen = _clamp(3 + t ~/ 3, 3, 11);
  final difficulty = number <= 5
      ? Difficulty.easy
      : (number <= 15 ? Difficulty.medium : Difficulty.hard);
  return LevelSpec(
    cols: cols,
    rows: rows,
    lineCount: lineCount,
    minLen: minLen,
    maxLen: maxLen,
    difficulty: difficulty,
  );
}

/// Generates a **provably-solvable** bent-line puzzle by reverse construction.
///
/// Lines are added one at a time. The invariant enforced at every placement is:
/// the new line's body cells are all empty AND the straight lane ahead of its
/// head (its corridor) is empty of already-placed lines. Because the solve order
/// is the reverse of the placement order, when a line threads off every line
/// placed *after* it is already gone and every line placed *before* it was never
/// in its corridor — so its lane is guaranteed clear.
///
/// [seed] makes a given level deterministic and reproducible.
Level generateLevel({required int seed, LevelSpec? spec, int? number}) {
  final s = spec ?? specForNumber(number ?? seed);
  final rng = Random(seed);
  final cols = s.cols;
  final rows = s.rows;

  final occupied = <Cell>{};
  final placed = <ArrowLine>[];
  const dirs = Direction.values;
  var nextId = 0;

  bool freeCell(Cell c) => c.inBounds(cols, rows) && !occupied.contains(c);

  bool corridorClear(Cell head, Direction dir) {
    var c = head.step(dir);
    while (c.inBounds(cols, rows)) {
      if (occupied.contains(c)) return false;
      c = c.step(dir);
    }
    return true;
  }

  /// Try to build one bent line ending at [head] and pointing [dir].
  /// Returns its tail→head path, or null if it couldn't reach [minLen].
  List<Cell>? buildBody(Cell head, Direction dir, int targetLen) {
    // The final segment must be along `dir`, so the cell before the head is
    // head - dir. Then walk backwards, turning to create bends.
    final back = <Cell>[head]; // head-first for now; reversed at the end
    final prev = head.step(dir.opposite);
    if (!freeCell(prev)) return null;
    back.add(prev);
    final used = {head, prev};

    var current = prev;
    var lastStep = dir.opposite; // direction we travelled to reach `current`
    while (back.length < targetLen) {
      // Candidate next steps: any free neighbour we haven't used. Bias toward
      // turning (not continuing straight) to produce hooks and bends.
      final options = <Direction>[];
      for (final d in dirs) {
        final n = current.step(d);
        if (freeCell(n) && !used.contains(n)) options.add(d);
      }
      if (options.isEmpty) break;
      // Prefer a turn ~65% of the time when one is available.
      final turns = options.where((d) => d != lastStep).toList();
      final Direction chosen;
      if (turns.isNotEmpty && (options.contains(lastStep) ? rng.nextInt(100) < 65 : true)) {
        chosen = turns[rng.nextInt(turns.length)];
      } else {
        chosen = options[rng.nextInt(options.length)];
      }
      final next = current.step(chosen);
      back.add(next);
      used.add(next);
      current = next;
      lastStep = chosen;
    }

    if (back.length < s.minLen) return null;
    return back.reversed.toList(); // tail → head
  }

  var stale = 0;
  final staleLimit = 60 + s.lineCount * 20;
  while (placed.length < s.lineCount && stale < staleLimit) {
    final dir = dirs[rng.nextInt(dirs.length)];
    final head = Cell(rng.nextInt(cols), rng.nextInt(rows));
    final targetLen = s.minLen + rng.nextInt(s.maxLen - s.minLen + 1);

    if (!freeCell(head) || !corridorClear(head, dir)) {
      stale++;
      continue;
    }
    final path = buildBody(head, dir, targetLen);
    if (path == null) {
      stale++;
      continue;
    }
    occupied.addAll(path);
    placed.add(ArrowLine(id: nextId++, path: path));
    stale = 0;
  }

  return Level(
    id: seed,
    cols: cols,
    rows: rows,
    lines: placed,
    difficulty: s.difficulty,
  );
}
