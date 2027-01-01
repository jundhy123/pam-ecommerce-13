import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Displays a centered modal dialog with a blurred backdrop and smooth
/// scale + fade entrance animation.
Future<T?> showWfashPopup<T>({
  required BuildContext context,
  required Widget child,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Tutup',
    barrierColor: Colors.black.withValues(alpha: .30),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (dialogContext, _, __) {
      return Center(
        child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: 24 + MediaQuery.viewInsetsOf(dialogContext).bottom,
          ),
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                decoration: BoxDecoration(
                  color: paper.withValues(alpha: .96),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.white, width: 1.4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .18),
                      blurRadius: 36,
                      offset: const Offset(0, 16),
                    ),
                    BoxShadow(
                      color: gold.withValues(alpha: .08),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(22),
                child: SingleChildScrollView(child: child),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, __, dialogChild) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      return BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 8 * animation.value,
          sigmaY: 8 * animation.value,
        ),
        child: FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: .88, end: 1).animate(curved),
            child: dialogChild,
          ),
        ),
      );
    },
  );
}

enum WfashPopupTone { success, warning, error, info }

/// Centered feedback popup with blurred background for every user action.
Future<void> showWfashFeedback({
  required BuildContext context,
  required String title,
  required String message,
  WfashPopupTone tone = WfashPopupTone.success,
  String buttonLabel = 'Mengerti',
}) {
  final (icon, accent) = switch (tone) {
    WfashPopupTone.success => (Icons.check_rounded, const Color(0xff276749)),
    WfashPopupTone.warning => (Icons.priority_high_rounded, const Color(0xffb7791f)),
    WfashPopupTone.error => (Icons.close_rounded, const Color(0xffc53030)),
    WfashPopupTone.info => (Icons.info_outline_rounded, charcoal),
  };

  return showWfashPopup<void>(
    context: context,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: .12),
            shape: BoxShape.circle,
            border: Border.all(color: accent.withValues(alpha: .35), width: 1.5),
          ),
          child: Icon(icon, color: accent, size: 30),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: muted, fontSize: 14, height: 1.45),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: tone == WfashPopupTone.error ? accent : charcoal,
            ),
            onPressed: () => Navigator.pop(context),
            child: Text(buttonLabel),
          ),
        ),
      ],
    ),
  );
}

/// Centered blurred input popup (tracking number, rejection note, etc.).
Future<String?> showWfashInputPopup({
  required BuildContext context,
  required String title,
  String? subtitle,
  required String label,
  String? hint,
  String confirmLabel = 'Simpan',
  IconData icon = Icons.edit_outlined,
  int maxLines = 1,
  bool destructive = false,
}) async {
  final controller = TextEditingController();
  String? errorText;

  final result = await showWfashPopup<String>(
    context: context,
    child: StatefulBuilder(
      builder: (dialogContext, setDialogState) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: destructive ? const Color(0xfffdecec) : goldSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: destructive ? const Color(0xffc53030) : charcoal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: const TextStyle(color: muted, fontSize: 12.5),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            autofocus: true,
            maxLines: maxLines,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              errorText: errorText,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        destructive ? const Color(0xffc53030) : charcoal,
                  ),
                  onPressed: () {
                    final value = controller.text.trim();
                    if (value.isEmpty) {
                      setDialogState(() => errorText = '$label wajib diisi.');
                      return;
                    }
                    Navigator.pop(dialogContext, value);
                  },
                  child: Text(confirmLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  controller.dispose();
  return result;
}

/// Elevated non-flat card with smooth staggered entrance and press scale.
class WfashElevatedCard extends StatefulWidget {
  const WfashElevatedCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.index = 0,
    this.borderColor,
    this.color = paper,
    this.radius = 20,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final int index;
  final Color? borderColor;
  final Color color;
  final double radius;

  @override
  State<WfashElevatedCard> createState() => _WfashElevatedCardState();
}

class _WfashElevatedCardState extends State<WfashElevatedCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final delayMs = (widget.index.clamp(0, 6)) * 55;
    final card = AnimatedScale(
      scale: _pressed ? .978 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Container(
        margin: widget.margin,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: widget.borderColor ?? line),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _pressed ? .04 : .07),
              blurRadius: _pressed ? 8 : 18,
              offset: Offset(0, _pressed ? 3 : 8),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: .7),
              blurRadius: 0,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(widget.radius),
          child: InkWell(
            borderRadius: BorderRadius.circular(widget.radius),
            onTap: widget.onTap,
            onHighlightChanged: widget.onTap == null
                ? null
                : (v) => setState(() => _pressed = v),
            child: Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 360 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 18),
          child: child,
        ),
      ),
      child: card,
    );
  }
}
