import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Reusable press-scale wrapper: shrinks smoothly to 0.96 on press (120ms)
/// and springs back on release.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: Duration(milliseconds: _pressed ? 110 : 220),
        curve: _pressed ? Curves.easeOutCubic : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Heart/favorite button with pop scale (1 -> 1.3 -> 1) micro-interaction.
class HeartPopButton extends StatefulWidget {
  const HeartPopButton({
    super.key,
    required this.active,
    required this.onTap,
    this.size = 18,
  });

  final bool active;
  final VoidCallback onTap;
  final double size;

  @override
  State<HeartPopButton> createState() => _HeartPopButtonState();
}

class _HeartPopButtonState extends State<HeartPopButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.34), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.34, end: 1.0), weight: 55),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    _ctrl.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: _scale,
        child: Material(
          color: Colors.white.withValues(alpha: .94),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _handleTap,
            child: Padding(
              padding: const EdgeInsets.all(6.5),
              child: Icon(
                widget.active
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: widget.size,
                color: widget.active ? terracotta : muted,
              ),
            ),
          ),
        ),
      );
}

/// Animated rolling integer / currency count-up.
class AnimatedIntText extends StatelessWidget {
  const AnimatedIntText({
    super.key,
    required this.value,
    required this.builder,
    this.duration = const Duration(milliseconds: 360),
  });

  final int value;
  final String Function(int) builder;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(end: value.toDouble()),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : duration,
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Text(builder(v.round())),
      );
}

/// Floating pill bottom navigation bar with a sliding soft-peach active pill.
class FloatingPillNav extends StatelessWidget {
  const FloatingPillNav({
    super.key,
    required this.items,
    required this.activeIndex,
    required this.onTap,
  });

  final List<FloatingNavItem> items;
  final int activeIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: line.withValues(alpha: .7)),
          boxShadow: [
            BoxShadow(
              color: cocoa.withValues(alpha: .12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotW = constraints.maxWidth / items.length;
            return Stack(
              children: [
                // Sliding soft peach pill background
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  left: activeIndex * slotW + 2,
                  top: 0,
                  bottom: 0,
                  width: slotW - 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tintPeach,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: _NavSlot(
                          item: items[i],
                          active: i == activeIndex,
                          onTap: () => onTap(i),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class FloatingNavItem {
  const FloatingNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badgeCount = 0,
    this.showDot = false,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badgeCount;
  final bool showDot;
}

class _NavSlot extends StatelessWidget {
  const _NavSlot({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? terracotta : muted;
    return PressableScale(
      scale: 0.92,
      onTap: onTap,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: active ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Badge(
                isLabelVisible: item.badgeCount > 0 || item.showDot,
                backgroundColor:
                    item.badgeCount > 0 ? errorRed : amberAccent,
                smallSize: item.badgeCount > 0 ? 16 : 8,
                label:
                    item.badgeCount > 0 ? Text('${item.badgeCount}') : null,
                child: Icon(
                  active ? item.activeIcon : item.icon,
                  color: color,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
