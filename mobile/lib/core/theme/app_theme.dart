import 'package:flutter/material.dart';

// Terracotta Paprika Design System (ZERO green as brand color)
const creamBg = Color(0xfffff7ed);
const paper = Color(0xffffffff);
const paprikaDeep = Color(0xffb73724);
const terracotta = Color(0xffe4572e);
const tangerine = Color(0xfff28c38);
const amberAccent = Color(0xfff2a93b);
const cocoa = Color(0xff2e2019);
const muted = Color(0xff8a7a6e);
const fieldFill = Color(0xfff7efe6);
const line = Color(0xffeddfd1);
const errorRed = Color(0xffc0392b);
const successGreen = Color(0xff2e7d52); // Small checkmarks/status only

// Soft section/summary tints (use sparingly, one tint per card)
const tintPeach = Color(0xffffe8d6);
const tintSand = Color(0xfffbeed3);
const tintBlush = Color(0xfffde3dc);
const tintSky = Color(0xffe3edf7);

// Compatibility aliases used across existing WFASH screens
const oliveDark = paprikaDeep;
const greenMid = terracotta;
const limeLight = tangerine;
const limeAccent = amberAccent;
const ink = cocoa;
const black = cocoa;
const charcoal = paprikaDeep;
const gold = amberAccent;
const goldSoft = tintPeach;
const ivory = creamBg;
const sand = fieldFill;

const wfashTerracottaGradient = LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [paprikaDeep, terracotta, tangerine],
);

const wfashGreenGradient = wfashTerracottaGradient;
const wfashHeaderGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [paprikaDeep, terracotta, tangerine],
);

// Order Status Semantic Palette
Color orderStatusColor(String status) => switch (status) {
      'Menunggu Pembayaran' => const Color(0xffd97706),
      'Menunggu Verifikasi' => const Color(0xff2563eb),
      'Diproses' => terracotta,
      'Dikirim' => const Color(0xff0284c7),
      'Selesai' => successGreen,
      'Dibatalkan' => errorRed,
      'rejected' => errorRed,
      'approved' => successGreen,
      'pending' => const Color(0xff2563eb),
      _ => muted,
    };

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status, this.compact = false});

  final String status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = orderStatusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 3.5 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: .28)),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w700,
          letterSpacing: .15,
        ),
      ),
    );
  }
}

/// Reusable pill-shaped primary button with Terracotta Paprika gradient & press scale.
class WfashGradientButton extends StatefulWidget {
  const WfashGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final double height;

  @override
  State<WfashGradientButton> createState() => _WfashGradientButtonState();
}

class _WfashGradientButtonState extends State<WfashGradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.loading;
    return AnimatedScale(
      scale: _pressed && !disabled ? .96 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: _pressed ? Curves.easeOutCubic : Curves.elasticOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: disabled
              ? const LinearGradient(
                  colors: [Color(0xffdfd3c7), Color(0xffdfd3c7)],
                )
              : wfashTerracottaGradient,
          borderRadius: BorderRadius.circular(999),
          boxShadow: disabled
              ? const []
              : [
                  BoxShadow(
                    color: terracotta.withValues(alpha: .32),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: disabled ? null : widget.onPressed,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: SizedBox(
              height: widget.height,
              child: Center(
                child: widget.loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, color: Colors.white, size: 19),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            widget.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: .2,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

ThemeData wfashTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: terracotta,
    brightness: Brightness.light,
  ).copyWith(
    primary: terracotta,
    onPrimary: Colors.white,
    secondary: amberAccent,
    onSecondary: cocoa,
    surface: paper,
    onSurface: cocoa,
    outline: line,
    error: errorRed,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: creamBg,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: creamBg,
      foregroundColor: cocoa,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: cocoa,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -.4,
      ),
    ),
    cardTheme: CardThemeData(
      color: paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      margin: EdgeInsets.zero,
    ),
    dividerTheme: const DividerThemeData(
      color: line,
      thickness: 1,
      space: 24,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: fieldFill,
      labelStyle: const TextStyle(color: muted, fontWeight: FontWeight.w500),
      hintStyle: const TextStyle(color: muted),
      prefixIconColor: muted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: const BorderSide(color: terracotta, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: const BorderSide(color: errorRed, width: 1.4),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: const BorderSide(color: errorRed, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: terracotta,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xffdfd3c7),
        disabledForegroundColor: muted,
        minimumSize: const Size(48, 52),
        elevation: 0,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          letterSpacing: .15,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: cocoa,
        backgroundColor: paper,
        minimumSize: const Size(48, 50),
        side: const BorderSide(color: line, width: 1.2),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: terracotta,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: paper,
      selectedColor: terracotta,
      side: const BorderSide(color: line),
      labelStyle: const TextStyle(
        color: cocoa,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      shape: const StadiumBorder(),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: paprikaDeep,
      unselectedLabelColor: muted,
      indicatorColor: terracotta,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: cocoa,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
