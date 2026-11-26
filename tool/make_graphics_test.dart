// Renders the Play feature graphic: the approved homidev scene (bubbles over
// hills) with the title and the code-drawn characters the app uses.
// Launcher and Play icons come from scripts/make_icons.py (v1.3).
//
//   flutter test tool/make_graphics_test.dart
//
// Writes:
//   store-assets/feature-graphic-1024x500.png                       Play feature graphic
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:echosteps/core/content.dart';
import 'package:echosteps/core/theme.dart';
import 'package:echosteps/widgets/characters.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const featureArt = 'assets/images/20261126-1452-echostep-image-05_raw.png';

Future<void> save(String path, int w, int h, void Function(Canvas c, Size s) draw) async {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec), Size(w.toDouble(), h.toDouble()));
  final img = await rec.endRecording().toImage(w, h);
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void milo(Canvas c, Rect box, {double mouth = 0.55}) {
  c.save();
  c.translate(box.left, box.top);
  MiloPainter(awake: 1, mouth: mouth, glow: 0.85).paint(c, box.size);
  c.restore();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Andika')
      ..addFont(rootBundle.load('assets/fonts/Andika-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Andika-Bold.ttf'));
    await loader.load();
  });

  test('feature graphic', () async {
    final codec = await ui.instantiateImageCodec(File(featureArt).readAsBytesSync());
    final scene = (await codec.getNextFrame()).image;
    await save('store-assets/feature-graphic-1024x500.png', 1024, 500, (c, s) {
      // A 1024 x 500 band of the square scene: the big bubbles and the hilltops.
      c.drawImageRect(scene, const Rect.fromLTWH(0, 210, 1024, 500), Offset.zero & s, Paint());
      // Darken behind the title so it reads on every screen.
      c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(s.width * 0.62, 0), [
            ES.canvasDeep.withValues(alpha: 0.7),
            ES.canvasDeep.withValues(alpha: 0),
          ]),
      );
      milo(c, Rect.fromLTWH(650, 170, 290, 290), mouth: 0.7);
      c.save();
      c.translate(860, 300);
      final pipShape = targets.first.mouth;
      PipPainter(
        beakOpen: pipShape.open,
        beakWidth: pipShape.width,
        flap: 0.4,
        glow: 0.4,
      ).paint(c, const Size(160, 160));
      c.restore();

      void text(String t, double x, double y, double size, Color color, {FontWeight weight = FontWeight.w700}) {
        final tp = TextPainter(
          text: TextSpan(
            text: t,
            style: TextStyle(fontFamily: 'Andika', fontSize: size, fontWeight: weight, color: color, height: 1.1),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: 540);
        tp.paint(c, Offset(x, y));
      }

      text('EchoSteps', 56, 120, 92, ES.cream);
      text('Speech & Imitation Lab', 60, 232, 38, ES.turquoise);
      text('Every sound makes magic', 60, 300, 32, ES.sunshine, weight: FontWeight.w400);
      // Small colour dots echoing the voice meter.
      for (var i = 0; i < 9; i++) {
        final h = 10 + 26 * (0.5 + 0.5 * math.sin(i * 0.9));
        c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(62 + i * 20.0, 400 - h, 12, h), const Radius.circular(6)),
          Paint()..color = [ES.coral, ES.sunshine, ES.turquoise, ES.lilac][i % 4],
        );
      }
    });
  });
}
