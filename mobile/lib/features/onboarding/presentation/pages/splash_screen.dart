import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/mascot_login_header.dart';

class WfashSplash extends StatefulWidget {
  const WfashSplash({super.key, required this.onComplete});
  final VoidCallback onComplete;

  @override
  State<WfashSplash> createState() => _WfashSplashState();
}

class _WfashSplashState extends State<WfashSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late final Animation<double> mascotIn;
  late final Animation<double> brandIn;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2700),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) finish();
        });
    mascotIn = controller.drive(
      CurveTween(curve: const Interval(0, .48, curve: Curves.easeOutCubic)),
    );
    brandIn = controller.drive(
      CurveTween(curve: const Interval(.22, .67, curve: Curves.easeInOutSine)),
    );
    controller.forward();
  }

  void finish() {
    if (finished || !mounted) return;
    finished = true;
    widget.onComplete();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => finish());
    }
    return Scaffold(
      backgroundColor: mascotHeader,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(
            child: CustomPaint(painter: MascotBackdropPainter()),
          ),
          SafeArea(
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = math.min(
                    310.0,
                    math.min(
                      constraints.maxWidth * .70,
                      constraints.maxHeight * .48,
                    ),
                  );
                  return Column(
                    key: const ValueKey('wfash-mascot-stage'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeTransition(
                        opacity: mascotIn,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .025),
                            end: Offset.zero,
                          ).animate(mascotIn),
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: .96,
                              end: 1,
                            ).animate(mascotIn),
                            child: SizedBox(
                              width: size,
                              height: size * 1.13,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  SizedBox(
                                    width: size * .76,
                                    height: size * .045,
                                    child: const CustomPaint(
                                      painter: _GroundShadow(),
                                    ),
                                  ),
                                  Semantics(
                                    label: 'Maskot panter WFASH',
                                    image: true,
                                    child: Image.asset(
                                      'assets/mascot/signature/fashion_panther.png',
                                      fit: BoxFit.contain,
                                      filterQuality: FilterQuality.medium,
                                      excludeFromSemantics: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FadeTransition(
                        opacity: brandIn,
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MascotWordmark(size: 38),
                            SizedBox(height: 10),
                            Text(
                              'FASHION • STYLE • LIFESTYLE',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: mascotNavy,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: finish,
                style: TextButton.styleFrom(foregroundColor: mascotNavy),
                child: const Text('Lewati'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroundShadow extends CustomPainter {
  const _GroundShadow();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 4 || size.height < 4) return;
    canvas.drawOval(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      Paint()
        ..color = mascotPurple.withValues(alpha: .18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }

  @override
  bool shouldRepaint(covariant _GroundShadow oldDelegate) => false;
}
