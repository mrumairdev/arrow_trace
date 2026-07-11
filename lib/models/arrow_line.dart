import 'direction.dart';

/// A cell on the puzzle grid. Column runs left→right, row top→bottom.
class Cell {
  const Cell(this.col, this.row);

  final int col;
  final int row;

  Cell step(Direction d, [int times = 1]) =>
      Cell(col + d.delta.dCol * times, row + d.delta.dRow * times);

  bool inBounds(int cols, int rows) =>
      col >= 0 && col < cols && row >= 0 && row < rows;

  @override
  bool operator ==(Object other) =>
      other is Cell && other.col == col && other.row == row;

  @override
  int get hashCode => Object.hash(col, row);

  @override
  String toString() => 'Cell($col, $row)';
}

/// A bent arrow-line: an ordered, orthogonally-connected [path] of cells running
/// from the tail (`path.first`) to the head (`path.last`), with an arrowhead at
/// the head. The arrowhead — and the direction the line slides — is the
/// direction of the final segment.
///
/// When tapped and clear, the line threads off the board head-first: the head
/// advances straight in [dir] and the body follows its own trail, so the only
/// cells that must be empty are those in the [corridorCells] straight ahead of
/// the head. Pure data + geometry — no Flutter — so it is unit-testable.
class ArrowLine {
  const ArrowLine({required this.id, required this.path})
    : assert(path.length >= 2, 'A line needs at least a head and one body cell');

  final int id;
  final List<Cell> path;

  Cell get head => path.last;
  Cell get tail => path.first;
  List<Cell> get cells => path;
  int get length => path.length;

  /// The direction of the arrowhead = the final segment's direction.
  Direction get dir {
    final a = path[path.length - 2];
    final b = path[path.length - 1];
    final dc = b.col - a.col;
    final dr = b.row - a.row;
    if (dc > 0) return Direction.right;
    if (dc < 0) return Direction.left;
    if (dr > 0) return Direction.down;
    return Direction.up;
  }

  /// The straight lane from just ahead of the head to the board edge, in [dir].
  /// The line can thread off iff none of these are occupied by another line.
  List<Cell> corridorCells(int cols, int rows) {
    final d = dir;
    final out = <Cell>[];
    var c = head.step(d);
    while (c.inBounds(cols, rows)) {
      out.add(c);
      c = c.step(d);
    }
    return out;
  }

  @override
  String toString() => 'ArrowLine(#$id ${path.first}→${path.last} ${dir.token})';
}
