import 'dart:ui';

/// An immutable pixel-space polyline with precomputed segment metrics, used to
/// render bent arrow-lines and to animate them threading off the board.
///
/// The "snake slide" is expressed as a moving window along an *extended* path
/// (the line's own points plus a straight extension beyond the head): drawing
/// the sub-path `[advance, advance + restLength]` and increasing `advance`
/// makes the head lead straight out while the body follows its own trail.
class PixelPath {
  PixelPath(this.points)
    : assert(points.length >= 2, 'Need at least two points') {
    var acc = 0.0;
    _cumulative.add(0);
    for (var i = 0; i < points.length - 1; i++) {
      final len = (points[i + 1] - points[i]).distance;
      _segLengths.add(len);
      acc += len;
      _cumulative.add(acc);
    }
    totalLength = acc;
  }

  final List<Offset> points;
  final List<double> _segLengths = [];
  final List<double> _cumulative = []; // length == points.length
  late final double totalLength;

  Offset get first => points.first;
  Offset get last => points.last;

  Offset pointAtDistance(double d) {
    if (d <= 0) return points.first;
    if (d >= totalLength) return points.last;
    for (var i = 0; i < _segLengths.length; i++) {
      if (d <= _cumulative[i + 1]) {
        final segLen = _segLengths[i];
        final t = segLen == 0 ? 0.0 : (d - _cumulative[i]) / segLen;
        return Offset.lerp(points[i], points[i + 1], t)!;
      }
    }
    return points.last;
  }

  /// Unit tangent (direction of travel) at distance [d].
  Offset tangentAtDistance(double d) {
    for (var i = 0; i < _segLengths.length; i++) {
      if (d <= _cumulative[i + 1] || i == _segLengths.length - 1) {
        final seg = points[i + 1] - points[i];
        final len = seg.distance;
        if (len == 0) continue;
        return seg / len;
      }
    }
    return const Offset(1, 0);
  }

  /// A sub-path of the polyline between two distances along it.
  Path subPath(double from, double to) {
    final p = Path();
    final lo = from.clamp(0.0, totalLength);
    final hi = to.clamp(0.0, totalLength);
    if (hi <= lo) return p;
    final startPt = pointAtDistance(lo);
    p.moveTo(startPt.dx, startPt.dy);
    var acc = 0.0;
    for (var i = 0; i < points.length - 1; i++) {
      final segEnd = acc + _segLengths[i];
      if (segEnd > lo && segEnd < hi) {
        final v = points[i + 1];
        p.lineTo(v.dx, v.dy);
      }
      acc = segEnd;
    }
    final endPt = pointAtDistance(hi);
    p.lineTo(endPt.dx, endPt.dy);
    return p;
  }
}
