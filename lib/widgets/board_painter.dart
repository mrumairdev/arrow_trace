import 'package:flutter/material.dart';

import '../game/line_geometry.dart';
import '../models/arrow_line.dart';
import '../models/direction.dart';
import '../theme/app_theme.dart';

/// Per-line animation state passed from [BoardView] to the painter.
class LineFx {
  const LineFx({
    this.advance = 0,
    this.opacity = 1,
    this.shake = Offset.zero,
    this.flash = false,
  });

  /// Distance (pixels) the line has threaded off along its extended path.
  final double advance;
  final double opacity;
  final Offset shake;
  final bool flash;
}

/// Renders the "Arrows" board: each bent [ArrowLine] as a rounded polyline in
/// its palette colour with an arrowhead at the head, plus an optional grid
/// overlay. Slide-off and shake are driven by per-line [fx].
class BoardPainter extends CustomPainter {
  BoardPainter({
    required this.cols,
    required this.rows,
    required this.cellSize,
    required this.origin,
    required this.lines,
    required this.strokeWidth,
    required this.gridColor,
    this.fx = const {},
    this.showGrid = false,
  });

  final int cols;
  final int rows;
  final double cellSize;
  final Offset origin;
  final List<ArrowLine> lines;
  final double strokeWidth;
  final Color gridColor;
  final Map<int, LineFx> fx;
  final bool showGrid;

  Offset _cellCenter(Cell c) => Offset(
    origin.dx + (c.col + 0.5) * cellSize,
    origin.dy + (c.row + 0.5) * cellSize,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (showGrid) _drawGrid(canvas);
    for (final line in lines) {
      _drawLine(canvas, line);
    }
  }

  void _drawGrid(Canvas canvas) {
    final paint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var c = 0; c <= cols; c++) {
      final x = origin.dx + c * cellSize;
      canvas.drawLine(
        Offset(x, origin.dy),
        Offset(x, origin.dy + rows * cellSize),
        paint,
      );
    }
    for (var r = 0; r <= rows; r++) {
      final y = origin.dy + r * cellSize;
      canvas.drawLine(
        Offset(origin.dx, y),
        Offset(origin.dx + cols * cellSize, y),
        paint,
      );
    }
  }

  void _drawLine(Canvas canvas, ArrowLine line) {
    final effect = fx[line.id] ?? const LineFx();
    if (effect.opacity <= 0) return;

    final color = effect.flash
        ? AppColors.heart
        : AppColors.lineColors[line.id % AppColors.lineColors.length];
    final paintColor = color.withValues(alpha: effect.opacity);

    // Cell centres (with any shake), plus a straight extension beyond the head
    // so the line can thread off head-first as `advance` grows.
    final pts = [for (final c in line.path) _cellCenter(c) + effect.shake];
    final d = line.dir.delta;
    final dirVec = Offset(d.dCol.toDouble(), d.dRow.toDouble());
    final headCenter = pts.last;
    final ext = (cols + rows + line.length + 2) * cellSize;
    final geo = PixelPath([...pts, headCenter + dirVec * ext]);

    final restLen = (line.length - 1) * cellSize;
    final from = effect.advance;
    final to = effect.advance + restLen;

    final body = Paint()
      ..color = paintColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(geo.subPath(from, to), body);

    // Arrowhead at the leading end, oriented by the path tangent there.
    final lead = geo.pointAtDistance(to);
    final tan = geo.tangentAtDistance(to);
    final normal = Offset(-tan.dy, tan.dx);
    final headLen = cellSize * 0.52;
    final tip = lead + tan * (headLen * 0.55);
    final left = lead - tan * (headLen * 0.30) + normal * (headLen * 0.55);
    final right = lead - tan * (headLen * 0.30) - normal * (headLen * 0.55);
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas.drawPath(head, Paint()..color = paintColor);
  }

  @override
  bool shouldRepaint(covariant BoardPainter old) =>
      old.lines != lines ||
      old.fx != fx ||
      old.fx.isNotEmpty ||
      fx.isNotEmpty ||
      old.showGrid != showGrid ||
      old.cellSize != cellSize ||
      old.origin != origin ||
      old.gridColor != gridColor;
}
