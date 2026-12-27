import 'package:flutter/material.dart';

const mascotNavy = Color(0xff29223e);
const mascotPurple = Color(0xff7055a5);
const mascotHeader = Color(0xffe9e4fa);
const mascotField = Color(0xfff3f0fa);

class MascotLoginHeader extends StatelessWidget {
  const MascotLoginHeader({super.key, required this.register});
  final bool register;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      return Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          CustomPaint(painter: const MascotBackdropPainter()),
          Positioned(
            right: width * .035,
            bottom: 4,
            width: width * .51,
            height: constraints.maxHeight * .97,
            child: Image.asset(
              register
                  ? 'assets/mascot/expressions/happy.png'
                  : 'assets/mascot/signature/fashion_panther.png',
              fit: BoxFit.contain,
              alignment: Alignment.bottomRight,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
          ),
          Positioned(
            left: width * .065,
            top: 24,
            width: width * .43,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MascotWordmark(),
                ),
                SizedBox(height: 10),
                Text(
                  'FASHION • STYLE • LIFESTYLE',
                  style: TextStyle(
                    color: mascotNavy,
                    fontSize: 10,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .6,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class MascotWordmark extends StatelessWidget {
  const MascotWordmark({super.key, this.size = 29});
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.pets_rounded, color: mascotPurple, size: size * .76),
      SizedBox(width: size * .2),
      Text(
        'WFASH',
        style: TextStyle(
          color: mascotNavy,
          fontSize: size,
          height: 1,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    ],
  );
}

class MascotBackdropPainter extends CustomPainter {
  const MascotBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [mascotHeader, Color(0xffd6d4f4), Color(0xffbae4ee)],
        ).createShader(bounds),
    );
    final sweep = Path()
      ..moveTo(size.width * .43, size.height)
      ..cubicTo(
        size.width * .52,
        size.height * .35,
        size.width * .75,
        size.height * .05,
        size.width,
        size.height * .14,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(sweep, Paint()..color = const Color(0x33ffffff));
  }

  @override
  bool shouldRepaint(covariant MascotBackdropPainter oldDelegate) => false;
}
