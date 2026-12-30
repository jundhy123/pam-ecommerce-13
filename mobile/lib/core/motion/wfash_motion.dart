import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// All custom motion observes the platform's reduced-motion preference.
abstract final class WfashMotion {
  static const quick = Duration(milliseconds: 160);
  static const standard = Duration(milliseconds: 280);
  static const entrance = Duration(milliseconds: 420);
  static const curve = Curves.easeOutCubic;
  static const exitCurve = Curves.easeInCubic;

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration duration(BuildContext context, Duration value) =>
      reduced(context) ? Duration.zero : value;
}

/// A short, capped sequence for the first visible sections or products.
class StaggerIn extends StatelessWidget {
  const StaggerIn({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (WfashMotion.reduced(context)) return child;
    final delay = math.min(index, 5) * .075;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 620),
      child: child,
      builder: (context, value, child) {
        final t = const Interval(
          0,
          1,
          curve: Curves.linear,
        ).transform(((value - delay) / (1 - delay)).clamp(0.0, 1.0));
        final eased = WfashMotion.curve.transform(t);
        return Opacity(
          opacity: eased,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - eased)),
            child: child,
          ),
        );
      },
    );
  }
}

/// Preserves tab state while easing the newly selected tab into view.
class TabMotion extends StatefulWidget {
  const TabMotion({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<TabMotion> createState() => _TabMotionState();
}

class _TabMotionState extends State<TabMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: WfashMotion.standard,
    value: 1,
  );

  @override
  void didUpdateWidget(covariant TabMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      if (WfashMotion.reduced(context)) {
        controller.value = 1;
      } else {
        controller.forward(from: 0);
      }
    } else if (!widget.active) {
      controller.value = 1;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (WfashMotion.reduced(context)) controller.value = 1;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eased = controller.drive(CurveTween(curve: WfashMotion.curve));
    return FadeTransition(
      opacity: eased,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, .018),
          end: Offset.zero,
        ).animate(eased),
        child: widget.child,
      ),
    );
  }
}

/// Crossfades a selected collection while its previous content exits.
class MotionSwap extends StatelessWidget {
  const MotionSwap({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: WfashMotion.duration(context, WfashMotion.standard),
    reverseDuration: WfashMotion.duration(context, WfashMotion.quick),
    switchInCurve: WfashMotion.curve,
    switchOutCurve: WfashMotion.exitCurve,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: .98, end: 1).animate(animation),
        child: child,
      ),
    ),
    child: child,
  );
}

/// Spring feedback leaves the wrapped button's native gesture handling intact.
class MotionPress extends StatefulWidget {
  const MotionPress({super.key, required this.child});
  final Widget child;

  @override
  State<MotionPress> createState() => _MotionPressState();
}

class _MotionPressState extends State<MotionPress>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController.unbounded(vsync: this, value: 1);

  void moveTo(double target) {
    if (WfashMotion.reduced(context)) {
      controller.value = 1;
      return;
    }
    controller.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 440, damping: 32),
        controller.value,
        target,
        0,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (WfashMotion.reduced(context)) controller.value = 1;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => moveTo(.97),
    onPointerUp: (_) => moveTo(1),
    onPointerCancel: (_) => moveTo(1),
    child: ScaleTransition(scale: controller, child: widget.child),
  );
}

/// A compact vertical count transition for the cart badge and result count.
class RollingValue extends StatelessWidget {
  const RollingValue({super.key, required this.value, this.style});
  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$value',
    child: ExcludeSemantics(
      child: AnimatedSwitcher(
        duration: WfashMotion.duration(context, WfashMotion.standard),
        switchInCurve: WfashMotion.curve,
        switchOutCurve: WfashMotion.exitCurve,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, .7),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: Text('$value', key: ValueKey(value), style: style),
      ),
    ),
  );
}

/// Shows a quiet placeholder only while an actual image is decoding.
class WfashImage extends StatelessWidget {
  const WfashImage(
    this.asset, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.excludeFromSemantics = false,
  });
  final String asset;
  final BoxFit fit;
  final Alignment alignment;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    fit: fit,
    alignment: alignment,
    excludeFromSemantics: excludeFromSemantics,
    frameBuilder: (context, child, frame, synchronous) {
      if (synchronous) return child;
      return Stack(
        fit: StackFit.expand,
        children: [
          if (frame == null)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xffe7dff0),
                    Color(0xfff4eff8),
                    Color(0xffe4dbea),
                  ],
                ),
              ),
            ),
          AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: WfashMotion.duration(context, WfashMotion.quick),
            child: child,
          ),
        ],
      );
    },
    errorBuilder: (context, error, stack) => const ColoredBox(
      color: Color(0xffe7dff0),
      child: Center(child: Icon(Icons.image_not_supported_outlined)),
    ),
  );
}

/// A small scroll-linked offset for the collection photograph only.
class CollectionParallax extends StatelessWidget {
  const CollectionParallax({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scrollable = Scrollable.maybeOf(context);
    if (WfashMotion.reduced(context) || scrollable == null) return child;
    return Flow(
      clipBehavior: Clip.hardEdge,
      delegate: _ParallaxDelegate(context, scrollable.position),
      children: [child],
    );
  }
}

class _ParallaxDelegate extends FlowDelegate {
  _ParallaxDelegate(this.context, this.position) : super(repaint: position);
  final BuildContext context;
  final ScrollPosition position;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(
        Size(constraints.maxWidth, constraints.maxHeight + 24),
      );

  @override
  void paintChildren(FlowPaintingContext context) {
    final box = this.context.findRenderObject() as RenderBox?;
    final y = box != null && box.attached
        ? box.localToGlobal(Offset.zero).dy
        : 0.0;
    final shift = (y * .035).clamp(0.0, 12.0);
    context.paintChild(
      0,
      transform: Matrix4.translationValues(0, -12 + shift, 0),
    );
  }

  @override
  bool shouldRepaint(covariant _ParallaxDelegate oldDelegate) =>
      position != oldDelegate.position || context != oldDelegate.context;
}

/// Shared page entrance and reverse exit for shopping destinations.
class WfashPageRoute<T> extends PageRouteBuilder<T> {
  WfashPageRoute({
    required BuildContext context,
    required WidgetBuilder builder,
  }) : super(
         transitionDuration: WfashMotion.duration(
           context,
           WfashMotion.standard,
         ),
         reverseTransitionDuration: WfashMotion.duration(
           context,
           WfashMotion.quick,
         ),
         pageBuilder: (context, animation, secondaryAnimation) =>
             builder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           if (WfashMotion.reduced(context)) return child;
           final curved = animation.drive(CurveTween(curve: WfashMotion.curve));
           return FadeTransition(
             opacity: curved,
             child: SlideTransition(
               position: Tween<Offset>(
                 begin: const Offset(.025, 0),
                 end: Offset.zero,
               ).animate(curved),
               child: child,
             ),
           );
         },
       );
}
