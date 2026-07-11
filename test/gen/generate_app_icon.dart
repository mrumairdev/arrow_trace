// One-off icon generator. Renders [AppIconPainter] to PNGs on disk.
// Run explicitly: flutter test test/gen/generate_app_icon.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:arrow_trace/branding/app_icon_art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Renders the icon into a [px]×[px] PNG, optionally inset by [inset] (0..1) of
/// the canvas so the art sits inside the adaptive-icon safe zone (transparent
/// margins around it).
Future<void> _render(String path, int px, {double inset = 0}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final pad = px * inset / 2;
  final artSize = Size(px - 2 * pad, px - 2 * pad);
  canvas.save();
  canvas.translate(pad, pad);
  const AppIconPainter().paint(canvas, artSize);
  canvas.restore();
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  test('generate app icon PNGs', () async {
    // Master source (full-bleed) for iOS / web / desktop / Android legacy.
    await _render('assets/icon/app_icon.png', 1024);
    // Android adaptive foreground: inset into the safe zone.
    await _render('assets/icon/app_icon_foreground.png', 1024, inset: 0.28);
  });
}
