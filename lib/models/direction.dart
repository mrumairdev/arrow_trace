/// The four orthogonal directions an arrow-line can point. Horizontal lines
/// point [left] or [right]; vertical lines point [up] or [down].
enum Direction { up, down, left, right }

extension DirectionGeometry on Direction {
  /// Unit step in grid space when moving one cell in this direction.
  /// Column runs left→right, row top→bottom.
  ({int dCol, int dRow}) get delta => switch (this) {
    Direction.up => (dCol: 0, dRow: -1),
    Direction.down => (dCol: 0, dRow: 1),
    Direction.left => (dCol: -1, dRow: 0),
    Direction.right => (dCol: 1, dRow: 0),
  };

  /// True for [left]/[right] (a horizontal line), false for [up]/[down].
  bool get isHorizontal => this == Direction.left || this == Direction.right;

  Direction get opposite => switch (this) {
    Direction.up => Direction.down,
    Direction.down => Direction.up,
    Direction.left => Direction.right,
    Direction.right => Direction.left,
  };

  String get token => switch (this) {
    Direction.up => 'U',
    Direction.down => 'D',
    Direction.left => 'L',
    Direction.right => 'R',
  };

  static Direction fromToken(String t) => switch (t) {
    'U' => Direction.up,
    'D' => Direction.down,
    'L' => Direction.left,
    'R' => Direction.right,
    _ => throw ArgumentError('Unknown direction token: $t'),
  };
}
