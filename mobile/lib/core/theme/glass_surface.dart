import 'dart:ui';

import 'package:flutter/material.dart';

const wfashText = Color(0xff28233b);
const wfashAccent = Color(0xff654791);
const wfashMuted = Color(0xff5f596e);

/// A pearl backdrop gives the translucent navigation a visible layer beneath it.
class WfashBackdrop extends StatelessWidget {
  const WfashBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xffe9e0f6), Color(0xfff8f5fc), Color(0xffe0eff1)],
        stops: [0, .49, 1],
      ),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const IgnorePointer(child: CustomPaint(painter: _PearlLines())),
        child,
      ],
    ),
  );
}

class _PearlLines extends CustomPainter {
  const _PearlLines();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: .55);
    for (var i = 0; i < 5; i++) {
      final path = Path()
        ..moveTo(size.width * .40 + i * 16, 0)
        ..cubicTo(
          size.width * 1.2,
          size.height * .09,
          size.width * .52,
          size.height * .27,
          size.width * 1.15,
          size.height * .37,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PearlLines oldDelegate) => false;
}

/// Use for the navigation surfaces, where the background remains visible.
class GlassSurface extends StatelessWidget {
  const GlassSurface({super.key, required this.child, this.radius = 24});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
          color: Color(0x182c1d49),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .70),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: .88)),
          ),
          child: child,
        ),
      ),
    ),
  );
}
