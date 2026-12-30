import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Original vector illustration for the WFASH opening sequence.
class FashionIllustration extends StatelessWidget {
  const FashionIllustration({super.key, required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(340, 350),
    painter: _FashionPainter(progress),
  );
}

class _FashionPainter extends CustomPainter {
  _FashionPainter(this.t);
  final double t;
  static const dark = Color(0xff1a1a1a);
  static const skin = Color(0xff999999);
  static const lightSkin = Color(0xffc2c2c2);
  static const cream = Color(0xffffffff);
  static const mauve = Color(0xff555555);

  double motion(double start, double end) {
    final v = ((t - start) / (end - start)).clamp(0.0, 1.0);
    return v * v * (3 - 2 * v);
  }

  void shape(Canvas c, Color color, void Function(Path) draw) {
    final p = Path();
    draw(p);
    c.drawPath(p, Paint()..color = color);
  }

  void stroke(Canvas c, Path p, Color color, [double width = 1.5]) {
    c.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void garment(Canvas c, {required bool jacket, required double sway}) {
    c.save();
    c.rotate(sway);
    final fabric = jacket ? dark : mauve;
    final seam = const Color(0xffa58a46);
    final hanger = Path()
      ..moveTo(-4, 4)
      ..cubicTo(-8, -5, 6, -7, 6, 0)
      ..quadraticBezierTo(6, 5, 0, 9)
      ..lineTo(0, 14)
      ..lineTo(-26, 25)
      ..lineTo(26, 25)
      ..lineTo(0, 14);
    stroke(c, hanger, dark, 2);
    final fabricPath = Path()
      ..moveTo(-12, 21)
      ..lineTo(-30, 28)
      ..lineTo(-43, 79)
      ..lineTo(-30, 84)
      ..lineTo(-20, 51)
      ..lineTo(-22, jacket ? 106 : 126)
      ..quadraticBezierTo(0, jacket ? 112 : 132, 22, jacket ? 106 : 126)
      ..lineTo(20, 51)
      ..lineTo(30, 84)
      ..lineTo(43, 79)
      ..lineTo(30, 28)
      ..lineTo(12, 21)
      ..quadraticBezierTo(0, 34, -12, 21)
      ..close();
    c.drawPath(
      fabricPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xff141414),
            fabric,
            const Color(0xff363636),
            fabric,
          ],
          stops: const [0, .30, .57, 1],
        ).createShader(const Rect.fromLTWH(-43, 21, 86, 112)),
    );
    shape(
      c,
      seam,
      (p) => p
        ..moveTo(-12, 21)
        ..lineTo(0, 37)
        ..lineTo(12, 21)
        ..quadraticBezierTo(0, 30, -12, 21)
        ..close(),
    );
    final details = Path()
      ..moveTo(0, 37)
      ..lineTo(0, 108)
      ..moveTo(-18, 76)
      ..lineTo(-7, 80)
      ..moveTo(18, 76)
      ..lineTo(7, 80)
      ..moveTo(-39, 75)
      ..lineTo(-29, 79)
      ..moveTo(39, 75)
      ..lineTo(29, 79)
      ..moveTo(-20, 101)
      ..quadraticBezierTo(0, 106, 20, 101);
    stroke(c, details, seam);
    if (jacket) {
      stroke(
        c,
        Path()
          ..moveTo(-12, 23)
          ..lineTo(-7, 43)
          ..lineTo(0, 38)
          ..lineTo(7, 43)
          ..lineTo(12, 23),
        seam,
        2,
      );
    } else {
      for (var y = 48.0; y < 98; y += 12) {
        c.drawCircle(Offset(3, y), 1.1, Paint()..color = cream);
      }
    }
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    c.save();
    c.scale(size.width / 340, size.height / 350);
    // A fitting-room arch and rail frame the two choices.
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(36, 16, 268, 302),
        const Radius.circular(132),
      ),
      Paint()..color = const Color(0xffe0e0e0),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(53, 34, 234, 279),
        const Radius.circular(116),
      ),
      Paint()..color = const Color(0xfff5f5f5),
    );
    stroke(
      c,
      Path()
        ..moveTo(19, 310)
        ..lineTo(321, 310),
      dark.withValues(alpha: .2),
    );
    c.drawOval(
      const Rect.fromLTWH(111, 308, 120, 12),
      Paint()..color = dark.withValues(alpha: .13),
    );
    final wobble = math.sin(t * math.pi * 5);
    c.save();
    c.translate(56, 70);
    garment(c, jacket: false, sway: .035 * wobble);
    c.restore();
    c.save();
    c.translate(284, 70);
    garment(c, jacket: true, sway: -.04 * wobble);
    c.restore();

    // Trousers and shoes.
    shape(
      c,
      dark,
      (p) => p
        ..moveTo(144, 220)
        ..lineTo(195, 220)
        ..lineTo(199, 262)
        ..lineTo(193, 306)
        ..lineTo(178, 306)
        ..lineTo(169, 263)
        ..lineTo(161, 305)
        ..lineTo(145, 305)
        ..lineTo(140, 261)
        ..close(),
    );
    stroke(
      c,
      Path()
        ..moveTo(169, 231)
        ..lineTo(169, 260)
        ..moveTo(148, 242)
        ..lineTo(155, 248)
        ..moveTo(187, 242)
        ..lineTo(181, 248),
      mauve,
    );
    shape(
      c,
      dark,
      (p) => p
        ..moveTo(145, 299)
        ..lineTo(161, 299)
        ..lineTo(161, 313)
        ..lineTo(135, 313)
        ..quadraticBezierTo(131, 308, 145, 299)
        ..close(),
    );
    shape(
      c,
      dark,
      (p) => p
        ..moveTo(178, 300)
        ..lineTo(193, 300)
        ..lineTo(205, 309)
        ..quadraticBezierTo(209, 314, 201, 314)
        ..lineTo(177, 314)
        ..close(),
    );
    // Shirt, neck, and arms.
    shape(
      c,
      cream,
      (p) => p
        ..moveTo(151, 145)
        ..quadraticBezierTo(169, 139, 188, 145)
        ..lineTo(201, 157)
        ..lineTo(210, 184)
        ..lineTo(195, 190)
        ..lineTo(191, 174)
        ..lineTo(198, 226)
        ..quadraticBezierTo(170, 235, 142, 226)
        ..lineTo(148, 174)
        ..lineTo(142, 190)
        ..lineTo(128, 184)
        ..lineTo(138, 157)
        ..close(),
    );
    shape(
      c,
      skin,
      (p) => p
        ..moveTo(159, 127)
        ..lineTo(159, 145)
        ..quadraticBezierTo(170, 156, 181, 145)
        ..lineTo(180, 126)
        ..close(),
    );
    final gesture = math.sin(t * math.pi * 4) * 2 * (1 - motion(.42, .58));
    shape(
      c,
      lightSkin,
      (p) => p
        ..moveTo(129, 181)
        ..lineTo(142, 187)
        ..lineTo(132, 207)
        ..lineTo(112, 183 + gesture)
        ..quadraticBezierTo(104, 176 + gesture, 109, 171 + gesture)
        ..quadraticBezierTo(114, 168 + gesture, 119, 178 + gesture)
        ..lineTo(130, 190)
        ..close(),
    );
    c.save();
    c.translate(200, 188);
    c.rotate(.70 * (1 - motion(.38, .58)) - .10 * motion(.58, .65));
    c.translate(-200, -188);
    shape(
      c,
      lightSkin,
      (p) => p
        ..moveTo(197, 185)
        ..lineTo(208, 180)
        ..lineTo(216, 165 - gesture)
        ..quadraticBezierTo(219, 159 - gesture, 224, 163 - gesture)
        ..lineTo(228, 169 - gesture)
        ..lineTo(214, 201)
        ..quadraticBezierTo(207, 209, 201, 198)
        ..close(),
    );
    c.restore();
    stroke(
      c,
      Path()
        ..moveTo(150, 215)
        ..quadraticBezierTo(170, 220, 190, 215),
      const Color(0xff888888),
    );

    // Turn the head toward each garment in turn.
    c.save();
    c.translate(170, 128);
    c.rotate(
      -.16 * motion(.17, .29) + .31 * motion(.31, .44) - .07 * motion(.56, .65),
    );
    c.translate(-170, -128);
    shape(
      c,
      dark,
      (p) => p
        ..moveTo(149, 112)
        ..cubicTo(140, 93, 149, 76, 171, 76)
        ..cubicTo(193, 74, 201, 96, 190, 118)
        ..lineTo(153, 130)
        ..close(),
    );
    shape(
      c,
      lightSkin,
      (p) => p
        ..moveTo(152, 100)
        ..quadraticBezierTo(170, 101, 183, 88)
        ..quadraticBezierTo(194, 101, 187, 120)
        ..quadraticBezierTo(182, 138, 169, 138)
        ..quadraticBezierTo(154, 134, 152, 117)
        ..close(),
    );
    c.drawOval(const Rect.fromLTWH(147, 109, 8, 12), Paint()..color = skin);
    stroke(
      c,
      Path()
        ..moveTo(160, 109)
        ..lineTo(165, 108)
        ..moveTo(176, 108)
        ..lineTo(181, 109),
      dark,
      2,
    );
    c.drawCircle(const Offset(163, 112), 1.6, Paint()..color = dark);
    c.drawCircle(const Offset(178, 112), 1.6, Paint()..color = dark);
    stroke(
      c,
      Path()
        ..moveTo(168, 124)
        ..quadraticBezierTo(173, 121, 177, 124),
      const Color(0xff666666),
      1.4,
    );
    c.restore();
    // A small question bubble reinforces the choice.
    final bubbleY = 57 + math.sin(t * math.pi * 4) * 2;
    c.drawCircle(Offset(204, bubbleY), 15, Paint()..color = cream);
    final tp = TextPainter(
      text: const TextSpan(
        text: '?',
        style: TextStyle(
          color: dark,
          fontFamily: 'Roboto',
          fontSize: 23,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(204 - tp.width / 2, bubbleY - tp.height / 2));
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _FashionPainter oldDelegate) =>
      oldDelegate.t != t;
}
