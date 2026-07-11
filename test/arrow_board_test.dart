import 'package:arrow_trace/game/arrow_board.dart';
import 'package:arrow_trace/models/arrow_line.dart';
import 'package:arrow_trace/models/direction.dart';
import 'package:arrow_trace/models/level.dart';
import 'package:flutter_test/flutter_test.dart';

ArrowLine line(int id, List<Cell> path) => ArrowLine(id: id, path: path);

void main() {
  group('ArrowLine geometry', () {
    test('direction is the final segment of the bent path', () {
      // …(0,3)→(1,3)→(1,2): last segment goes up.
      final l = line(0, const [Cell(0, 3), Cell(1, 3), Cell(1, 2)]);
      expect(l.dir, Direction.up);
      expect(l.head, const Cell(1, 2));
      expect(l.tail, const Cell(0, 3));
    });

    test('corridor is the straight lane ahead of the head', () {
      final l = line(0, const [Cell(0, 1), Cell(1, 1), Cell(2, 1)]); // →right
      expect(l.corridorCells(5, 4), const [Cell(3, 1), Cell(4, 1)]);
    });
  });

  group('ArrowBoard', () {
    test('a line with a clear lane threads off and is removed', () {
      final board = ArrowBoard(
        5,
        4,
        [line(0, const [Cell(0, 1), Cell(1, 1), Cell(2, 1)])],
      );
      expect(board.tap(0).moved, isTrue);
      expect(board.remaining, 0);
      expect(board.isSolved, isTrue);
    });

    test('a blocked line returns blocked and does not mutate the board', () {
      final board = ArrowBoard(5, 5, [
        line(0, const [Cell(0, 2), Cell(1, 2), Cell(2, 2)]), // →right
        line(1, const [Cell(3, 4), Cell(3, 3), Cell(3, 2)]), // ↑ up, sits in #0's lane
      ]);
      expect(board.tap(0).blocked, isTrue);
      expect(board.remaining, 2, reason: 'blocked tap must not remove a line');

      expect(board.tap(1).moved, isTrue); // clear the blocker first
      expect(board.tap(0).moved, isTrue);
      expect(board.isSolved, isTrue);
    });

    test('lineAt hit-tests any cell of a bent line', () {
      final board = ArrowBoard.fromLevel(
        Level(
          id: 1,
          cols: 5,
          rows: 5,
          lines: [
            line(7, const [Cell(1, 3), Cell(1, 2), Cell(2, 2)]),
          ],
        ),
      );
      expect(board.lineAt(const Cell(1, 3))?.id, 7); // tail
      expect(board.lineAt(const Cell(1, 2))?.id, 7); // bend
      expect(board.lineAt(const Cell(2, 2))?.id, 7); // head
      expect(board.lineAt(const Cell(0, 0)), isNull);
    });

    test('tapping an unknown id is treated as blocked', () {
      final board = ArrowBoard(3, 3, [
        line(0, const [Cell(1, 2), Cell(1, 1)]),
      ]);
      expect(board.tap(99).blocked, isTrue);
      expect(board.remaining, 1);
    });
  });
}
