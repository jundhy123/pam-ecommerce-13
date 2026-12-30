import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A close-up of the jacket crossing the camera. [progress] runs from 0 to 1.
class JacketClothTransition extends StatelessWidget {
  const JacketClothTransition({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ClothPainter(progress),
        ),
      ),
    ),
  );
}

class _ClothPainter extends CustomPainter {
  const _ClothPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress <= 0 || progress >= 1) return;
    final w = size.width;
    final h = size.height;
    final clothWidth = w * 1.72;
    final left = w * (1.13 - 2.96 * progress);
    final wave = math.sin(progress * math.pi);
    canvas.save();
    canvas.translate(left, 0);

    // Curved, asymmetric edges give the moving fabric a soft silhouette.
    final cloth = Path()
      ..moveTo(w * .04, -h * .12)
      ..cubicTo(-w * .13, h * .20, w * .13, h * .55, -w * .04, h * 1.12)
      ..lineTo(clothWidth, h * 1.12)
      ..cubicTo(
        clothWidth + w * .10,
        h * .70,
        clothWidth - w * .14,
        h * .26,
        clothWidth - w * .03,
        -h * .12,
      )
      ..close();
    canvas.clipPath(cloth);
    final bounds = Rect.fromLTWH(-w * .15, 0, clothWidth + w * .3, h);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff101010), Color(0xff343434), Color(0xff141414)],
        ).createShader(bounds),
    );

    // Broad light and shadow bands bend with the fabric.
    for (var i = 0; i < 5; i++) {
      final x = w * (.04 + i * .35);
      final bend = w * (.09 + .045 * wave);
      final band = Path()
        ..moveTo(x, -h * .12)
        ..cubicTo(x - bend, h * .25, x + bend, h * .60, x - bend, h * 1.12)
        ..lineTo(x + w * .32 - bend, h * 1.12)
        ..cubicTo(
          x + w * .32 + bend,
          h * .60,
          x + w * .32 - bend,
          h * .25,
          x + w * .32,
          -h * .12,
        )
        ..close();
      final shade = Rect.fromLTWH(x - bend, 0, w * .48, h);
      canvas.drawPath(
        band,
        Paint()
          ..shader = const LinearGradient(
            colors: [
              Color(0x88000000),
              Color(0x55303030),
              Color(0x55707070),
              Color(0x66080808),
            ],
            stops: [0, .30, .56, 1],
          ).createShader(shade),
      );
    }

    // A folded lapel catches light along its rolled edge.
    final lapel = Path()
      ..moveTo(w * .40, -h * .10)
      ..cubicTo(w * .53, h * .12, w * .79, h * .36, w * .96, h * .53)
      ..lineTo(w * .65, h * .83)
      ..cubicTo(w * .72, h * .49, w * .34, h * .16, w * .40, -h * .10)
      ..close();
    final lapelBounds = Rect.fromLTWH(w * .32, 0, w * .69, h * .85);
    canvas.drawPath(
      lapel,
      Paint()
        ..color = const Color(0x99000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      lapel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff292929),
            Color(0xff494949),
            Color(0xff222222),
            Color(0xff121212),
          ],
          stops: [0, .32, .65, 1],
        ).createShader(lapelBounds),
    );

    // Fine diagonal weave, clipped to the moving cloth.
    final weave = Paint()
      ..color = const Color(0x16787878)
      ..strokeWidth = .65;
    final step = math.max(4.0, w / 75);
    for (double y = -clothWidth; y < h + clothWidth; y += step) {
      canvas.drawLine(
        Offset(-w * .15, y),
        Offset(clothWidth + w * .15, y + clothWidth * .42),
        weave,
      );
    }

    // A tailored seam and small stitches distinguish it as jacket fabric.
    final seam = Path()
      ..moveTo(w * .56, -h * .08)
      ..cubicTo(w * .38, h * .22, w * .92, h * .58, w * .77, h * 1.08);
    canvas.drawPath(
      seam,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xaa0b0b0b),
    );
    final stitch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x889b8348);
    for (final metric in seam.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 7) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + 3, metric.length)),
          stitch,
        );
      }
    }
    final zipper = Path()
      ..moveTo(w * .97, h * .50)
      ..cubicTo(w * .90, h * .66, w * .80, h * .84, w * .73, h * 1.08);
    canvas.drawPath(
      zipper,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = const Color(0xff101010),
    );
    final teeth = Paint()
      ..strokeWidth = 1.1
      ..color = const Color(0xff81734e);
    for (final metric in zipper.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 5) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent == null) continue;
        final normal = Offset(-tangent.vector.dy, tangent.vector.dx) * 2;
        canvas.drawLine(tangent.position - normal, tangent.position + normal, teeth);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ClothPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
