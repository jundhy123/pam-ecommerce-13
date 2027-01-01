import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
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
  late final Animation<double> emblemIn;
  late final Animation<double> logoIn;
  late final Animation<double> taglineIn;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) finish();
      });
    emblemIn = controller.drive(
      CurveTween(curve: const Interval(0.0, 0.30, curve: Curves.easeOutCubic)),
    );
    logoIn = controller.drive(
      CurveTween(curve: const Interval(0.14, 0.48, curve: Curves.easeOutCubic)),
    );
    taglineIn = controller.drive(
      CurveTween(curve: const Interval(0.28, 0.62, curve: Curves.easeOutCubic)),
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
      backgroundColor: creamBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Column(
              key: const ValueKey('wfash-foodie-splash'),
              mainAxisSize: MainAxisSize.min,
              children: [
                // Illustration with soft lime glow behind
                FadeTransition(
                  opacity: emblemIn,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, .12),
                      end: Offset.zero,
                    ).animate(emblemIn),
                    child: ScaleTransition(
                      scale: Tween<double>(begin: .85, end: 1).animate(emblemIn),
                      child: SizedBox(
                        width: 196,
                        height: 196,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 170,
                              height: 170,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: tintPeach,
                              ),
                            ),
                            Container(
                              width: 126,
                              height: 126,
                              decoration: BoxDecoration(
                                gradient: wfashTerracottaGradient,
                                borderRadius: BorderRadius.circular(36),
                                boxShadow: [
                                  BoxShadow(
                                    color: terracotta.withValues(alpha: .32),
                                    blurRadius: 28,
                                    offset: const Offset(0, 14),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.shopping_bag_rounded,
                                color: Colors.white,
                                size: 62,
                              ),
                            ),
                            // Soft ground shadow oval
                            Positioned(
                              bottom: 12,
                              child: Container(
                                width: 112,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: oliveDark.withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: logoIn,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, .2),
                      end: Offset.zero,
                    ).animate(logoIn),
                    child: const WfashWordmark(size: 44),
                  ),
                ),
                const SizedBox(height: 10),
                FadeTransition(
                  opacity: taglineIn,
                  child: const Text(
                    'Fashion pilihan, dikirim cepat',
                    style: TextStyle(
                      color: muted,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16, top: 8),
                child: TextButton(
                  onPressed: finish,
                  style: TextButton.styleFrom(foregroundColor: muted),
                  child: const Text('Lewati'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
