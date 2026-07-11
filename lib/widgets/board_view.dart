import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/arrow_board.dart';
import '../models/arrow_line.dart';
import '../models/direction.dart';
import '../models/level.dart';
import '../theme/app_theme.dart';
import 'board_painter.dart';

/// Interactive "Arrows" board. Tapping a clear line threads it off head-first
/// (ease-in accelerate); tapping a blocked line shakes it, flashes it red, and
/// reports a blocked move. Reports [onWin] when the board is empty.
class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.level,
    required this.active,
    required this.onWin,
    required this.onBlocked,
    this.onSlide,
    this.resetToken = 0,
    this.showGrid = false,
  });

  final Level level;

  /// When false (won / game over) taps are ignored.
  final bool active;

  final VoidCallback onWin;

  /// Called once per blocked tap. The parent decides the life penalty.
  final VoidCallback onBlocked;

  /// Called when a line successfully begins sliding off (for haptics / SFX).
  final VoidCallback? onSlide;

  /// Change this value to rebuild the board (restart / next level).
  final int resetToken;

  /// Toggles the grid / layer overlay (the `#` button).
  final bool showGrid;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView> with TickerProviderStateMixin {
  late ArrowBoard _board;

  double _cellSize = 0;
  Offset _origin = Offset.zero;

  static const double _padding = 18;

  /// Cells never shrink below this; larger boards overflow and can be panned
  /// so arrows that fall off-screen stay reachable.
  static const double _minCell = 52;

  // Slide-off animation (one at a time).
  AnimationController? _slideCtrl;
  ArrowLine? _slidingLine;
  double _slideTravel = 0;

  // Blocked shake animation.
  AnimationController? _shakeCtrl;
  ArrowLine? _shakeLine;
  Offset _shakeDir = Offset.zero;

  @override
  void initState() {
    super.initState();
    _board = ArrowBoard.fromLevel(widget.level);
  }

  @override
  void didUpdateWidget(covariant BoardView old) {
    super.didUpdateWidget(old);
    if (widget.resetToken != old.resetToken ||
        widget.level.id != old.level.id) {
      _resetBoard();
    }
  }

  @override
  void dispose() {
    _slideCtrl?.dispose();
    _shakeCtrl?.dispose();
    super.dispose();
  }

  void _resetBoard() {
    _slideCtrl?.dispose();
    _slideCtrl = null;
    _shakeCtrl?.dispose();
    _shakeCtrl = null;
    setState(() {
      _board = ArrowBoard.fromLevel(widget.level);
      _slidingLine = null;
      _shakeLine = null;
    });
  }

  Offset _dirVec(ArrowLine line) {
    final d = line.dir.delta;
    return Offset(d.dCol.toDouble(), d.dRow.toDouble());
  }

  void _onTapUp(TapUpDetails d) {
    if (!widget.active || _slidingLine != null || _cellSize <= 0) return;
    final col = ((d.localPosition.dx - _origin.dx) / _cellSize).floor();
    final row = ((d.localPosition.dy - _origin.dy) / _cellSize).floor();
    final cell = Cell(col, row);
    if (!cell.inBounds(_board.cols, _board.rows)) return;
    final line = _board.lineAt(cell);
    if (line == null) return;

    if (_board.canSlide(line)) {
      _startSlide(line);
      widget.onSlide?.call();
    } else {
      _startShake(line);
      widget.onBlocked();
    }
  }

  void _startSlide(ArrowLine line) {
    // Remove from logic now (updates occupancy / win); keep drawing until the
    // slide animation completes.
    _board.tap(line.id);
    final restLen = (line.length - 1) * _cellSize;
    _slideTravel = (_board.cols + _board.rows) * _cellSize + restLen;
    final ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _slideCtrl = ctrl;
    _slidingLine = line;
    ctrl.addListener(() => setState(() {}));
    ctrl.forward().whenComplete(() {
      if (!mounted) return;
      ctrl.dispose();
      if (_slideCtrl == ctrl) {
        setState(() {
          _slidingLine = null;
          _slideCtrl = null;
        });
        if (_board.isSolved) widget.onWin();
      }
    });
  }

  void _startShake(ArrowLine line) {
    _shakeCtrl?.dispose();
    _shakeDir = _dirVec(line);
    final ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _shakeCtrl = ctrl;
    _shakeLine = line;
    ctrl.addListener(() => setState(() {}));
    ctrl.forward().whenComplete(() {
      if (!mounted) return;
      ctrl.dispose();
      if (_shakeCtrl == ctrl) {
        setState(() {
          _shakeLine = null;
          _shakeCtrl = null;
        });
      }
    });
  }

  /// Computes cell size / origin and returns the canvas size. Cells shrink to
  /// fit the box, but never below [_minCell]; when the board is larger than the
  /// box the canvas grows past it so the surrounding [InteractiveViewer] can pan.
  Size _computeGeometry(Size box) {
    final cols = widget.level.cols;
    final rows = widget.level.rows;
    final fitW = (box.width - 2 * _padding) / cols;
    final fitH = (box.height - 2 * _padding) / rows;
    _cellSize = math.max(math.min(fitW, fitH), _minCell);
    final boardW = cols * _cellSize;
    final boardH = rows * _cellSize;
    final canvasW = math.max(boardW + 2 * _padding, box.width);
    final canvasH = math.max(boardH + 2 * _padding, box.height);
    _origin = Offset((canvasW - boardW) / 2, (canvasH - boardH) / 2);
    return Size(canvasW, canvasH);
  }

  @override
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = Size(constraints.maxWidth, constraints.maxHeight);
        final canvas = _computeGeometry(box);
        final overflows = canvas.width > box.width || canvas.height > box.height;

        final strokeWidth = (_cellSize * 0.30).clamp(6.0, 22.0);
        final drawLines = [
          ..._board.lines,
          ?_slidingLine,
        ];

        final fx = <int, LineFx>{};
        if (_slidingLine != null && _slideCtrl != null) {
          final eased = Curves.easeIn.transform(_slideCtrl!.value);
          final t = _slideCtrl!.value;
          fx[_slidingLine!.id] = LineFx(
            advance: _slideTravel * eased,
            opacity: t < 0.7 ? 1.0 : (1 - (t - 0.7) / 0.3).clamp(0.0, 1.0),
          );
        }
        if (_shakeLine != null && _shakeCtrl != null) {
          final amp = _cellSize * 0.16;
          final wobble = math.sin(_shakeCtrl!.value * math.pi * 3);
          fx[_shakeLine!.id] = LineFx(
            shake: _shakeDir * (amp * wobble),
            flash: true,
          );
        }

        final boardCanvas = SizedBox(
          width: canvas.width,
          height: canvas.height,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: _onTapUp,
            child: CustomPaint(
              size: canvas,
              painter: BoardPainter(
                cols: widget.level.cols,
                rows: widget.level.rows,
                cellSize: _cellSize,
                origin: _origin,
                lines: drawLines,
                strokeWidth: strokeWidth,
                gridColor: surfaces.subtle.withValues(alpha: 0.22),
                fx: fx,
                showGrid: widget.showGrid,
              ),
            ),
          ),
        );

        if (!overflows) return boardCanvas;

        // Board is bigger than the viewport — let the player pan to reach the
        // arrows that fall off-screen.
        return InteractiveViewer(
          constrained: false,
          scaleEnabled: false,
          child: boardCanvas,
        );
      },
    );
  }
}
