import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

// Compatibility aliases used across existing WFASH files.
const mascotNavy = ink;
const mascotPurple = greenMid;
const mascotHeader = oliveDark;
const mascotField = fieldFill;

/// Brand wordmark in the reference "Foodie." dual-tone style: "WF" dark + "ASH" lime + ".".
class WfashWordmark extends StatelessWidget {
  const WfashWordmark({
    super.key,
    this.size = 36,
    this.onDark = false,
  });

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final mainColor = onDark ? Colors.white : cocoa;
    final accentColor = onDark ? const Color(0xffffe2b0) : terracotta;
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.1,
          height: 1,
        ),
        children: [
          TextSpan(text: 'WF', style: TextStyle(color: mainColor)),
          TextSpan(text: 'ASH', style: TextStyle(color: accentColor)),
          TextSpan(text: '.', style: TextStyle(color: mainColor)),
        ],
      ),
    );
  }
}

/// Clean geometric shopping emblem (zero animal/mascot imagery).
class WfashMonogram extends StatelessWidget {
  const WfashMonogram({
    super.key,
    this.size = 44,
    this.dark = false,
  });

  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: dark ? wfashGreenGradient : null,
        color: dark ? null : Colors.white,
        borderRadius: BorderRadius.circular(size * .3),
        boxShadow: [
          BoxShadow(
            color: (dark ? greenMid : ink).withValues(alpha: .22),
            blurRadius: size * .35,
            offset: Offset(0, size * .14),
          ),
        ],
      ),
      child: Icon(
        Icons.shopping_bag_rounded,
        color: dark ? Colors.white : oliveDark,
        size: size * .52,
      ),
    );
  }
}

/// Foodie-style rounded-bottom olive-to-lime gradient header for Login/Register.
class MascotLoginHeader extends StatelessWidget {
  const MascotLoginHeader({super.key, required this.register});
  final bool register;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: wfashHeaderGradient,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: [
            // Soft organic lime highlight blob behind illustration
            Positioned(
              right: -28,
              top: 12,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xffffc38a).withValues(alpha: .22),
                ),
              ),
            ),
            Positioned(
              right: 22,
              bottom: 18,
              child: Container(
                width: 132,
                height: 152,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: .5)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: Image.asset(
                    register
                        ? 'assets/images/shirt.jpg'
                        : 'assets/images/fashion.jpg',
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 170,
              bottom: 34,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const WfashWordmark(size: 32, onDark: true),
                  const SizedBox(height: 10),
                  Text(
                    register
                        ? 'Gabung sekarang,\ntampil beda tiap hari.'
                        : 'Gaya pilihanmu,\nsampai depan pintu.',
                    style: const TextStyle(
                      color: Color(0xfff1f7e6),
                      fontSize: 13.5,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class MascotWordmark extends WfashWordmark {
  const MascotWordmark({super.key, super.size = 29, super.onDark = false});
}

class MascotBackdropPainter extends CustomPainter {
  const MascotBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = creamBg);
    canvas.drawCircle(
      Offset(size.width * .5, size.height * .40),
      size.width * .34,
      Paint()..color = limeAccent.withValues(alpha: .16),
    );
  }

  @override
  bool shouldRepaint(covariant MascotBackdropPainter oldDelegate) => false;
}
