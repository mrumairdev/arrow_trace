import 'package:arrow_trace/models/arrow_line.dart';
import 'package:arrow_trace/models/level.dart';
import 'package:arrow_trace/theme/app_theme.dart';
import 'package:arrow_trace/widgets/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Drives the interactive board end-to-end: tapping clear arrows threads them
/// off and empties the board (win); a blocked arrow reports blocked and leaves
/// the board intact until its blocker is removed.
void main() {
  ArrowLine line(int id, List<Cell> path) => ArrowLine(id: id, path: path);

  Widget host(
    Level level, {
    required VoidCallback onWin,
    required VoidCallback onBlocked,
  }) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 400,
            height: 400,
            child: BoardView(
              level: level,
              active: true,
              onWin: onWin,
              onBlocked: onBlocked,
            ),
          ),
        ),
      ),
    );
  }

  // Cell centre in the widget's local space: padding 18, square cells.
  Offset cellCenter(Level level, int c, int r) {
    const pad = 18.0;
    final cell = ((400 - 2 * pad) / level.cols) < ((400 - 2 * pad) / level.rows)
        ? (400 - 2 * pad) / level.cols
        : (400 - 2 * pad) / level.rows;
    final ox = pad + ((400 - 2 * pad) - level.cols * cell) / 2;
    final oy = pad + ((400 - 2 * pad) - level.rows * cell) / 2;
    return Offset(ox + (c + 0.5) * cell, oy + (r + 0.5) * cell);
  }

  testWidgets('tapping both free arrows clears the board and wins', (tester) async {
    var won = false;
    var blocked = 0;
    final level = Level(
      id: 1,
      cols: 4,
      rows: 4,
      lines: [
        line(0, const [Cell(2, 1), Cell(3, 1)]), // →right, free at edge
        line(1, const [Cell(1, 2), Cell(1, 3)]), // ↓down, free at edge
      ],
    );

    await tester.pumpWidget(
      host(level, onWin: () => won = true, onBlocked: () => blocked++),
    );
    final tl = tester.getTopLeft(find.byType(BoardView));

    await tester.tapAt(tl + cellCenter(level, 3, 1));
    await tester.pumpAndSettle();
    expect(won, isFalse, reason: 'one line still remains');

    await tester.tapAt(tl + cellCenter(level, 1, 3));
    await tester.pumpAndSettle();

    expect(blocked, 0);
    expect(won, isTrue);
  });

  Widget sized(Level level, double w, double h) => MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: w,
          height: h,
          child: BoardView(level: level, active: true, onWin: () {}, onBlocked: () {}),
        ),
      ),
    ),
  );

  testWidgets('a board larger than the viewport becomes pannable', (tester) async {
    final big = Level(
      id: 1,
      cols: 12,
      rows: 16,
      lines: [line(0, const [Cell(0, 0), Cell(1, 0)])],
    );
    await tester.pumpWidget(sized(big, 300, 300));
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('a board that fits is not wrapped in a pan viewer', (tester) async {
    final small = Level(
      id: 2,
      cols: 3,
      rows: 3,
      lines: [line(0, const [Cell(0, 0), Cell(1, 0)])],
    );
    await tester.pumpWidget(sized(small, 600, 600));
    expect(find.byType(InteractiveViewer), findsNothing);
  });

  testWidgets('a blocked arrow reports blocked and clears after its blocker goes', (tester) async {
    var won = false;
    var blocked = 0;
    final level = Level(
      id: 2,
      cols: 5,
      rows: 5,
      lines: [
        line(0, const [Cell(0, 2), Cell(1, 2), Cell(2, 2)]), // →right, blocked
        line(1, const [Cell(3, 4), Cell(3, 3), Cell(3, 2)]), // ↑up, sits in #0's lane
      ],
    );

    await tester.pumpWidget(
      host(level, onWin: () => won = true, onBlocked: () => blocked++),
    );
    final tl = tester.getTopLeft(find.byType(BoardView));

    await tester.tapAt(tl + cellCenter(level, 2, 2)); // head of #0 (blocked)
    await tester.pumpAndSettle();
    expect(blocked, 1);
    expect(won, isFalse);

    await tester.tapAt(tl + cellCenter(level, 3, 2)); // head of #1
    await tester.pumpAndSettle();
    await tester.tapAt(tl + cellCenter(level, 2, 2)); // #0 now clear
    await tester.pumpAndSettle();
    expect(won, isTrue);
  });
}
