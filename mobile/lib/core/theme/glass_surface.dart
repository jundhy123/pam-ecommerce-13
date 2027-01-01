import 'package:flutter/material.dart';

import 'app_theme.dart';

const wfashText = cocoa;
const wfashAccent = terracotta;
const wfashGold = amberAccent;
const wfashMuted = muted;

/// Warm cream backdrop matching the Terracotta Paprika palette.
class WfashBackdrop extends StatelessWidget {
  const WfashBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: creamBg,
        child: child,
      );
}

/// Crisp white elevated surface for floating navigation chrome.
class GlassSurface extends StatelessWidget {
  const GlassSurface({super.key, required this.child, this.radius = 28});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: line.withValues(alpha: .7)),
          boxShadow: [
            BoxShadow(
              color: cocoa.withValues(alpha: .10),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: child,
      );
}
