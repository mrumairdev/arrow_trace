import '../models/arrow_line.dart';
import '../models/direction.dart';
import '../models/level.dart';

const _up = Direction.up;
const _dn = Direction.down;
const _rt = Direction.right;

/// Builds a line from a tail cell and a list of 90°-connected [steps]; the
/// arrowhead ends up on the last cell, pointing along the final step.
ArrowLine _line(int id, int col, int row, List<Direction> steps) {
  var c = Cell(col, row);
  final path = <Cell>[c];
  for (final d in steps) {
    c = c.step(d);
    path.add(c);
  }
  return ArrowLine(id: id, path: path);
}

/// Hand-crafted teaching levels. They introduce the mechanic gently — tap to
/// slide, then that order matters, then bent (hooked) lines — before the game
/// hands off to the procedural generator, which scales complexity endlessly.
final List<Level> kLevels = [
  // 1 — two free arrows: learn to tap.
  Level(
    id: 1,
    cols: 4,
    rows: 4,
    difficulty: Difficulty.easy,
    lines: [
      _line(0, 2, 1, [_rt]),
      _line(1, 1, 2, [_dn]),
    ],
  ),

  // 2 — a hooked line blocked until its blocker clears: order matters.
  Level(
    id: 2,
    cols: 5,
    rows: 5,
    difficulty: Difficulty.easy,
    lines: [
      _line(0, 0, 3, [_up, _rt, _rt]), // L-hook, points right; blocked by #1
      _line(1, 3, 4, [_up, _up]), // sits in #0's lane; free itself
    ],
  ),

  // 3 — bends and a short dependency chain.
  Level(
    id: 3,
    cols: 6,
    rows: 7,
    difficulty: Difficulty.easy,
    lines: [
      _line(0, 1, 1, [_rt, _rt, _dn]), // points down; blocked by #1
      _line(1, 0, 4, [_rt, _rt, _rt]), // crosses #0's lane; free
      _line(2, 5, 1, [_dn, _dn]), // free
    ],
  ),
];
