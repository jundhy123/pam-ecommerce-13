import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A continuous ease with zero velocity and acceleration at both ends.
double smoothPhase(double t, double start, double end) {
  final x = ((t - start) / (end - start)).clamp(0.0, 1.0);
  return (x * x * x * (x * (x * 6 - 15) + 10)).clamp(0.0, 1.0);
}

/// Draws the supplied logo layers on one canvas, without rebuilding widgets
/// or decoding images on animation ticks.
class BrandLogoReveal extends StatefulWidget {
  const BrandLogoReveal({super.key, required this.animation});

  final Animation<double> animation;

  @override
  State<BrandLogoReveal> createState() => _BrandLogoRevealState();
}

class _BrandLogoRevealState extends State<BrandLogoReveal> {
  final images = <String, ui.Image>{};
  static const names = ['ribbon', 'hanger', 'sparkle', 'wordmark'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final decoded = await Future.wait(
      names.map((name) async {
        final data = await rootBundle.load('assets/wfash_splash/$name.png');
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        final frame = await codec.getNextFrame();
        codec.dispose();
        return frame.image;
      }),
    );
    if (!mounted) {
      for (final image in decoded) {
        image.dispose();
      }
      return;
    }
    setState(
      () => images.addEntries(
        Iterable.generate(names.length, (i) => MapEntry(names[i], decoded[i])),
      ),
    );
  }

  @override
  void dispose() {
    for (final image in images.values) {
      image.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SizedBox(
      key: const ValueKey('wfash-logo-stage'),
      width: constraints.maxWidth,
      height: constraints.maxWidth * 725 / 860,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _LogoPainter(widget.animation, Map.of(images)),
        ),
      ),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.animation, this.images) : super(repaint: animation);

  final Animation<double> animation;
  final Map<String, ui.Image> images;

  static final _tracePath =
      (Path()
            ..moveTo(43, 226)
            ..cubicTo(100, 246, 170, 421, 228, 484)
            ..quadraticBezierTo(245, 502, 270, 464)
            ..lineTo(416, 259)
            ..quadraticBezierTo(430, 238, 446, 264)
            ..lineTo(586, 477)
            ..quadraticBezierTo(608, 502, 632, 466)
            ..lineTo(815, 234))
          .computeMetrics()
          .first;

  static const _bounds = {
    'ribbon': Rect.fromLTWH(25, 211, 813, 328),
    'hanger': Rect.fromLTWH(192, 4, 483, 231),
    'sparkle': Rect.fromLTWH(733, 98, 110, 111),
    'wordmark': Rect.fromLTWH(4, 595, 848, 125),
  };

  void drawLayer(Canvas canvas, String name, {double opacity = 1, Rect? dest}) {
    final image = images[name];
    if (image == null || opacity <= 0) return;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      dest ?? _bounds[name]!,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(255, 255, 255, opacity),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = animation.value;
    final trace = smoothPhase(t, .04, .46);
    final ribbon = smoothPhase(t, .19, .66);
    final hanger = smoothPhase(t, .34, .72);
    final sparkle = smoothPhase(t, .56, .79);
    final wordmark = smoothPhase(t, .58, .85);
    canvas.save();
    canvas.scale(size.width / 860, size.height / 725);

    if (trace > 0 && ribbon < 1) {
      canvas.drawPath(
        _tracePath.extractPath(0, _tracePath.length * trace),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = Color.fromRGBO(212, 175, 112, .8 * (1 - ribbon)),
      );
    }

    if (ribbon > 0) {
      canvas.save();
      if (ribbon < 1) {
        final y = 211 + 328 * (1 - ribbon);
        final tilt = 38 * math.sin(ribbon * math.pi);
        canvas.clipPath(
          Path()
            ..moveTo(25, y + tilt)
            ..lineTo(838, y - tilt)
            ..lineTo(838, 539)
            ..lineTo(25, 539)
            ..close(),
        );
      }
      drawLayer(canvas, 'ribbon');
      canvas.restore();
    }
    if (hanger > 0) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(192, 4, 483 * hanger, 231));
      drawLayer(canvas, 'hanger');
      canvas.restore();
    }
    if (sparkle > 0) {
      final rect = _bounds['sparkle']!;
      drawLayer(
        canvas,
        'sparkle',
        opacity: sparkle,
        dest: Rect.fromCenter(
          center: rect.center,
          width: rect.width * (.82 + .18 * sparkle),
          height: rect.height * (.82 + .18 * sparkle),
        ),
      );
    }
    if (wordmark > 0) {
      drawLayer(
        canvas,
        'wordmark',
        opacity: wordmark,
        dest: _bounds['wordmark']!.shift(Offset(0, 10 * (1 - wordmark))),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.animation != animation || oldDelegate.images != images;
}
