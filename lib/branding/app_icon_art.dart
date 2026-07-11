import 'package:flutter/material.dart';

/// Draws the Arrow Trace launcher icon: a rainbow-bordered rounded square over a
/// dark grid panel, with four glossy directional arrows (red, yellow, blue,
/// green). Resolution-independent — used to generate the platform icon PNGs.
class AppIconPainter extends CustomPainter {
  const AppIconPainter();

  static const _red = Color(0xFFF5333F);
  static const _blue = Color(0xFF17A6FF);
  static const _green = Color(0xFF3BE24A);
  static const _yellow = Color(0xFFFFC61A);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);

    final margin = s * 0.018;
    final borderW = s * 0.045;
    final outer = RRect.fromRectAndRadius(
      Rect.fromLTWH(margin, margin, s - 2 * margin, s - 2 * margin),
      Radius.circular(s * 0.205),
    );

    // Rainbow border ring.
    const rainbow = [
      Color(0xFF17A6FF), Color(0xFF19E0E0), Color(0xFF3BE24A),
      Color(0xFFD8E21A), Color(0xFFFFC61A), Color(0xFFFF7A1A),
      Color(0xFFF5333F), Color(0xFFE032C8), Color(0xFF9B3BFF),
      Color(0xFF17A6FF),
    ];
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = const SweepGradient(colors: rainbow).createShader(outer.outerRect),
    );

    // Dark grid panel.
    final panelRect = Rect.fromLTWH(
      margin + borderW,
      margin + borderW,
      s - 2 * (margin + borderW),
      s - 2 * (margin + borderW),
    );
    final panel = RRect.fromRectAndRadius(
      panelRect,
      Radius.circular(s * 0.165),
    );
    canvas.drawRRect(
      panel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E2636), Color(0xFF0C1018)],
        ).createShader(panelRect),
    );

    canvas.save();
    canvas.clipRRect(panel);
    _drawGrid(canvas, panelRect, s);
    canvas.restore();

    // Arrows (points are panel-normalised, tail → head).
    Offset p(double nx, double ny) =>
        Offset(panelRect.left + nx * panelRect.width,
            panelRect.top + ny * panelRect.height);

    final t = panelRect.width * 0.115; // body thickness
    _arrow(canvas, [p(0.13, 0.15), p(0.60, 0.15), p(0.60, 0.40)], _red, t);
    _arrow(canvas, [p(0.85, 0.15), p(0.85, 0.58)], _yellow, t);
    _arrow(canvas, [p(0.17, 0.85), p(0.17, 0.33)], _blue, t);
    _arrow(canvas, [p(0.85, 0.80), p(0.38, 0.80), p(0.38, 0.44)], _green, t);
  }

  void _drawGrid(Canvas canvas, Rect r, double s) {
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = s * 0.004;
    final groove = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..strokeWidth = s * 0.004;
    const n = 5;
    for (var i = 1; i < n; i++) {
      final x = r.left + r.width * i / n;
      final y = r.top + r.height * i / n;
      canvas.drawLine(Offset(x, r.top), Offset(x, r.bottom), groove);
      canvas.drawLine(Offset(x + 1, r.top), Offset(x + 1, r.bottom), line);
      canvas.drawLine(Offset(r.left, y), Offset(r.right, y), groove);
      canvas.drawLine(Offset(r.left, y + 1), Offset(r.right, y + 1), line);
    }
  }

  void _arrow(Canvas canvas, List<Offset> pts, Color color, double t) {
    final head = pts.last;
    final prev = pts[pts.length - 2];
    final dir = (head - prev) / (head - prev).distance;
    final normal = Offset(-dir.dy, dir.dx);
    final hl = t * 1.05; // arrowhead length
    final hw = t * 0.98; // arrowhead half-width

    // Tail knob.
    final dr = t * 0.72;
    canvas.drawCircle(pts.first, dr, Paint()..color = color);

    // Body — end just short of the arrowhead so the cap doesn't overshoot.
    final body = [...pts];
    body[body.length - 1] = head - dir * (t * 0.25);
    final path = Path()..moveTo(body.first.dx, body.first.dy);
    for (var i = 1; i < body.length; i++) {
      path.lineTo(body[i].dx, body[i].dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = t
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Arrowhead.
    final tip = head + dir * hl;
    final left = head + normal * hw;
    final right = head - normal * hw;
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close(),
      Paint()..color = color,
    );

    // Glossy sheen: a lighter core line + a highlight on the knob.
    final sheen = Color.lerp(color, Colors.white, 0.38)!;
    canvas.drawPath(
      path,
      Paint()
        ..color = sheen.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = t * 0.34
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(
      pts.first - Offset(dr * 0.3, dr * 0.35),
      dr * 0.42,
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo((head + normal * hw * 0.55).dx, (head + normal * hw * 0.55).dy)
        ..lineTo((head - normal * hw * 0.55).dx, (head - normal * hw * 0.55).dy)
        ..close(),
      Paint()..color = sheen.withValues(alpha: 0.4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A ready-to-embed widget of the app icon (handy for splash / about screens).
class AppIcon extends StatelessWidget {
  const AppIcon({super.key, this.size = 96});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: const AppIconPainter(),
  );
}
