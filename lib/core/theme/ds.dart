/// ReadFlow Design System v3 — Neo-Brutalist Warm Cream
/// ─────────────────────────────────────────────────────────────────────────────
/// Warm cream palette, flat ink "pop" shadows, Fraunces display serif,
/// dyslexia-friendly body font unchanged.
/// ─────────────────────────────────────────────────────────────────────────────
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInputFormatter, FilteringTextInputFormatter;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../local/dyslexia_settings.dart';

export 'package:flutter/services.dart' show TextInputFormatter, FilteringTextInputFormatter;

// ─── Colour Palette ───────────────────────────────────────────────────────────

class AppColors {
  AppColors._();

  // ── Core warm-cream backgrounds ──────────────────────────────────────────
  static const Color pageBg      = Color(0xFFF5EFDD); // warm cream
  static const Color creamSoft   = Color(0xFFEEE4CB); // slightly deeper cream
  static const Color surface     = Color(0xFFFCFAF2); // card near-white
  static const Color surfaceWarm = Color(0xFFFCFAF2); // alias for card
  static const Color surfaceCard = Color(0xFFFCFAF2); // alias for card

  // ── Ink (borders, text, shadows) ─────────────────────────────────────────
  static const Color ink         = Color(0xFF322C21); // warm near-black
  static const Color inkSub      = Color(0xFF6B604A); // muted warm ink
  static const Color inkMuted    = Color(0xFF9B8E74); // very muted

  // ── Borders ──────────────────────────────────────────────────────────────
  static const Color border      = Color(0xFF322C21); // INK borders (dark!)
  static const Color borderLight = Color(0xFFEEE4CB); // light fill only

  // ── Brand accent ─────────────────────────────────────────────────────────
  static const Color primary       = Color(0xFFC45A33); // terracotta
  static const Color primaryDark   = Color(0xFF9B3E1E); // terracotta shadow
  static const Color primaryLight  = Color(0xFFF5E0D5); // terracotta tint

  // ── Playful palette tokens ───────────────────────────────────────────────
  static const Color sun           = Color(0xFFF2C33C); // warm yellow
  static const Color sunFg         = Color(0xFF322C21);
  static const Color berry         = Color(0xFFD24B3C); // coral-red
  static const Color berryFg       = Color(0xFFFCFAF2);
  static const Color berryDark     = Color(0xFFA83020); // berry shadow
  static const Color leaf          = Color(0xFF5AB77A); // soft green
  static const Color leafFg        = Color(0xFF322C21);
  static const Color sky           = Color(0xFF78B0CF); // dusty sky blue
  static const Color skyFg         = Color(0xFF322C21);

  // ── rf* aliases (backward-compat) ────────────────────────────────────────
  static const Color rfRed         = berry;
  static const Color rfRedLight    = Color(0xFFFFECEB);
  static const Color rfYellow      = sun;
  static const Color rfYellowLight = Color(0xFFFFF9E0);
  static const Color rfGreen       = leaf;
  static const Color rfGreenLight  = Color(0xFFE3F7EC);
  static const Color rfSalmon      = Color(0xFFE8667A);
  static const Color rfSalmonLight = Color(0xFFFFECF0);
  static const Color rfInk         = ink;

  // ── Legacy gradient colors (kept for backward compat) ────────────────────
  static const Color purple        = Color(0xFF8B72FF);
  static const Color purpleDark    = Color(0xFF6C52E8);
  static const Color purpleLight   = Color(0xFFEFEBFF);
  static const Color purplePastel  = Color(0xFFC8BBFF);
  static const Color purpleGlow    = Color(0xFFA898FF);
  static const Color teal          = Color(0xFF00C9A7);
  static const Color tealDark      = Color(0xFF00A889);
  static const Color tealLight     = Color(0xFFD0FFF5);
  static const Color coral         = Color(0xFFFF6B6B);
  static const Color coralLight    = Color(0xFFFFEEEE);
  static const Color amber         = Color(0xFFFFB830);
  static const Color amberLight    = Color(0xFFFFF3D0);
  static const Color lime          = Color(0xFF7ED321);
  static const Color limeLight     = Color(0xFFEEFFD4);
  static const Color gold          = Color(0xFFFFB830);
  static const Color goldLight     = Color(0xFFFFF3D0);
  static const Color streakOrange  = Color(0xFFFF7A2F);
  static const Color pink          = Color(0xFFFF5FA0);
  static const Color pinkLight     = Color(0xFFFFE8F3);

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const Color success      = Color(0xFF2DD36F);
  static const Color successLight = Color(0xFFDFFAEB);
  static const Color error        = Color(0xFFFF4B55);
  static const Color errorLight   = Color(0xFFFFECED);
  static const Color warning      = Color(0xFFFFB830);
  static const Color warningLight = Color(0xFFFFF3D0);

  // Legacy page backgrounds
  static const Color pageBg2      = Color(0xFFF7F7F7);
}

// ─── Gradient Library ─────────────────────────────────────────────────────────

class AppGradients {
  AppGradients._();

  static const LinearGradient purple = LinearGradient(
    colors: [Color(0xFFA898FF), Color(0xFF8B72FF), Color(0xFF6C52E8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient teal = LinearGradient(
    colors: [Color(0xFF5EECD8), Color(0xFF00C9A7), Color(0xFF00A889)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient coral = LinearGradient(
    colors: [Color(0xFFFF9A9A), Color(0xFFFF6B6B), Color(0xFFE84A4A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient amber = LinearGradient(
    colors: [Color(0xFFFFD770), Color(0xFFFFB830), Color(0xFFFF9500)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sky = LinearGradient(
    colors: [Color(0xFF89DFFF), Color(0xFF4EC9F8), Color(0xFF1FA7E8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pink = LinearGradient(
    colors: [Color(0xFFFF8FC8), Color(0xFFFF5FA0), Color(0xFFE0397C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lime = LinearGradient(
    colors: [Color(0xFFA8E63D), Color(0xFF7ED321), Color(0xFF5CA318)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient hero = LinearGradient(
    colors: [Color(0xFFA898FF), Color(0xFF8B72FF), Color(0xFF6845E0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmSurface = LinearGradient(
    colors: [Color(0xFFFFFDF9), Color(0xFFF5F0E8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ─── Radius Scale ─────────────────────────────────────────────────────────────

class AppRadius {
  AppRadius._();
  static const double xs   =  8;
  static const double sm   = 14;
  static const double md   = 18;
  static const double lg   = 24;
  static const double xl   = 28;
  static const double xl2  = 32;
  static const double xl3  = 40;
  static const double xxl  = 40;  // alias
  static const double full = 999;
}

// ─── Shadow Scale ─────────────────────────────────────────────────────────────
/// Neo-brutalist flat "pop" shadows: solid ink offset, zero blur.

class AppShadows {
  AppShadows._();

  // ── Neo-brutalist pop shadows (primary) ──────────────────────────────────
  static const List<BoxShadow> pop = [
    BoxShadow(
      color: AppColors.ink,
      offset: Offset(0, 4),
      blurRadius: 0,
    ),
  ];

  static const List<BoxShadow> popLg = [
    BoxShadow(
      color: AppColors.ink,
      offset: Offset(0, 6),
      blurRadius: 0,
    ),
  ];

  static const List<BoxShadow> popXl = [
    BoxShadow(
      color: AppColors.ink,
      offset: Offset(0, 8),
      blurRadius: 0,
    ),
  ];

  static List<BoxShadow> popColor(Color c, {double dy = 6}) => [
    BoxShadow(color: c, offset: Offset(0, dy), blurRadius: 0),
  ];

  // ── Legacy soft/float shadows (kept for backward compat) ─────────────────
  static List<BoxShadow> get card => [
    BoxShadow(color: const Color(0xFF322C21).withOpacity(0.12), blurRadius: 0, offset: const Offset(0, 6)),
  ];

  static List<BoxShadow> get soft => [
    BoxShadow(color: const Color(0xFF322C21).withOpacity(0.08), blurRadius: 0, offset: const Offset(0, 4)),
  ];

  static List<BoxShadow> get float => [
    BoxShadow(color: const Color(0xFF322C21).withOpacity(0.15), blurRadius: 0, offset: const Offset(0, 8)),
  ];

  static List<BoxShadow> glow(Color c) => [
    BoxShadow(color: c.withOpacity(0.40), blurRadius: 24, spreadRadius: 0, offset: const Offset(0, 4)),
    BoxShadow(color: c.withOpacity(0.20), blurRadius: 48, spreadRadius: 4, offset: const Offset(0, 8)),
  ];

  static List<BoxShadow> glowSoft(Color c) => [
    BoxShadow(color: c.withOpacity(0.22), blurRadius: 18, spreadRadius: 0, offset: const Offset(0, 4)),
  ];

  static List<BoxShadow> get bottomNav => [
    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, -6)),
    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, -2)),
  ];
}

// ─── Typography ───────────────────────────────────────────────────────────────
/// Headings → Fraunces (display serif) in normal mode, unchanged in dyslexia mode.
/// Body → unchanged from current (dyslexia settings respected as before).

class AppText {
  AppText._();

  static TextStyle head(
    double size, {
    Color color        = AppColors.ink,
    FontWeight w       = FontWeight.w700,
    double? height,
    double? letterSpacing,
    bool italic        = false,
  }) {
    final style = FontStyle.values[italic ? 1 : 0];
    if (DyslexiaSettings.enabled) {
      // Keep dyslexia-friendly font for dyslexia mode — no change
      return GoogleFonts.lexend(
        fontSize: size, fontWeight: w, color: color,
        fontStyle: style,
        letterSpacing: letterSpacing ?? 0.15, height: height ?? 1.3,
      );
    }
    // Normal mode → Fraunces display serif
    return GoogleFonts.fraunces(
      fontSize: size, fontWeight: w, color: color,
      fontStyle: style,
      letterSpacing: letterSpacing ?? -0.02 * size,
      height: height ?? 1.1,
    );
  }

  static TextStyle body(
    double size, {
    Color color  = AppColors.ink,
    FontWeight w = FontWeight.w400,
    double? height,
  }) {
    // Dyslexia mode → Lexend (wide letter-spacing, open forms)
    if (DyslexiaSettings.enabled) {
      return GoogleFonts.lexend(
        fontSize: size, fontWeight: w, color: color,
        letterSpacing: 0.5, height: height ?? 1.7,
      );
    }
    // Normal mode → Nunito (rounded, friendly, easy to read for kids)
    return GoogleFonts.nunito(
      fontSize: size, fontWeight: w, color: color,
      letterSpacing: 0.1, height: height ?? 1.55,
    );
  }

  static TextStyle passage(double size) {
    if (DyslexiaSettings.enabled) {
      return GoogleFonts.lexend(
        fontSize: 19, fontWeight: FontWeight.w500, color: AppColors.ink,
        letterSpacing: 0.6, height: 1.8, wordSpacing: 6,
      );
    }
    // Normal mode → Nunito for passage reading
    return GoogleFonts.nunito(
      fontSize: size, fontWeight: FontWeight.w500, color: AppColors.ink,
      letterSpacing: 0.15, height: 1.75, wordSpacing: 3,
    );
  }
}

// ─── Dot-Grid Background ──────────────────────────────────────────────────────

class DotGridPainter extends CustomPainter {
  const DotGridPainter({this.color = const Color(0x0D322C21), this.spacing = 22});
  final Color  color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(DotGridPainter old) =>
      old.color != color || old.spacing != spacing;
}

/// Wraps a child in the warm cream dot-grid background.
class DotGridBackground extends StatelessWidget {
  const DotGridBackground({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.pageBg,
      child: CustomPaint(
        painter: const DotGridPainter(),
        child: child,
      ),
    );
  }
}

// ─── Dyslexia Reading Width ───────────────────────────────────────────────────

class DyslexiaReadingWidth extends StatelessWidget {
  const DyslexiaReadingWidth({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Consumer<DyslexiaSettings>(
      builder: (_, settings, __) {
        if (!settings.dyslexiaMode) return child;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: child,
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// REUSABLE MICRO-WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

/// Neo-brutalist chip — ink border + cream-soft fill.
class AppChip extends StatelessWidget {
  const AppChip(
    this.label, {
    super.key,
    this.emoji,
    this.bg    = AppColors.creamSoft,
    this.color = AppColors.ink,
  });
  final String  label;
  final String? emoji;
  final Color   bg;
  final Color   color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (emoji != null) ...[
          Text(emoji!, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
        ],
        Text(label, style: AppText.body(13, color: color, w: FontWeight.w600)),
      ]),
    );
  }
}

/// Rounded pill tag — level badge, category label, etc.
class AppPill extends StatelessWidget {
  const AppPill(
    this.label, {
    super.key,
    this.bg   = AppColors.purpleLight,
    this.fg   = AppColors.purple,
    this.icon,
  });
  final String  label;
  final Color   bg, fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 5)],
        Text(label, style: AppText.head(12, color: fg)),
      ]),
    );
  }
}

/// Icon inside a rounded-square container.
class AppIconBox extends StatelessWidget {
  const AppIconBox(
    this.icon, {
    super.key,
    this.color   = AppColors.primary,
    this.size    = 20,
    this.padding = 10,
  });
  final IconData icon;
  final Color  color;
  final double size, padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color.withOpacity(0.13),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, color: color, size: size),
    );
  }
}

/// Neo-brutalist card — ink 2px border + pop shadow + warm surface.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding    = const EdgeInsets.all(20),
    this.color      = AppColors.surface,
    this.borderColor,
    this.useSoftShadow = false,
    this.radius,
  });
  final Widget     child;
  final EdgeInsets padding;
  final Color      color;
  final Color?     borderColor;
  final bool       useSoftShadow;
  final double?    radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius ?? AppRadius.xl2),
        border: Border.all(color: borderColor ?? AppColors.ink, width: 2),
        boxShadow: useSoftShadow ? AppShadows.soft : AppShadows.popLg,
      ),
      child: child,
    );
  }
}

/// Full-width primary button — terracotta fill + flat offset shadow (presses on tap).
class AppPrimaryBtn extends StatefulWidget {
  const AppPrimaryBtn({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color    = AppColors.primary,
    this.loading  = false,
    this.gradient,
  });
  final String    label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color     color;
  final bool      loading;
  final Gradient? gradient; // ignored in v3 — kept for API compat

  @override
  State<AppPrimaryBtn> createState() => _AppPrimaryBtnState();
}

class _AppPrimaryBtnState extends State<AppPrimaryBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    // Shadow color: slightly darker than button
    final shadowColor = Color.lerp(widget.color, Colors.black, 0.28)!;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: widget.loading ? widget.color.withOpacity(0.5) : widget.color,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.ink, width: 2),
          boxShadow: widget.loading || _pressed
              ? null
              : [BoxShadow(color: shadowColor, offset: const Offset(0, 8), blurRadius: 0)],
        ),
        child: widget.loading
            ? const Center(child: SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 20, color: Colors.white),
                  const SizedBox(width: 8),
                ],
                Text(widget.label, style: AppText.head(16, color: Colors.white)),
              ]),
      ),
    );
  }
}

/// Full-width ghost/outline button — card bg + ink border + pop shadow.
class AppOutlineBtn extends StatefulWidget {
  const AppOutlineBtn({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = AppColors.ink,
  });
  final String    label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color     color;

  @override
  State<AppOutlineBtn> createState() => _AppOutlineBtnState();
}

class _AppOutlineBtnState extends State<AppOutlineBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.ink, width: 2),
          boxShadow: _pressed
              ? null
              : AppShadows.pop,
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: 18, color: widget.color),
            const SizedBox(width: 7),
          ],
          Text(widget.label, style: AppText.head(16, color: widget.color)),
        ]),
      ),
    );
  }
}

/// Styled input field — consistent across all auth + form screens.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.obscure    = false,
    this.keyboardType,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.suffixIcon,
  });
  final TextEditingController controller;
  final String    hint;
  final IconData? icon;
  final bool      obscure;
  final TextInputType? keyboardType;
  final int?      maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final Widget?   suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller:      controller,
      obscureText:     obscure,
      keyboardType:    keyboardType,
      maxLength:       maxLength,
      inputFormatters: inputFormatters,
      onChanged:       onChanged,
      style: AppText.body(15),
      decoration: InputDecoration(
        hintText:     hint,
        hintStyle:    AppText.body(15, color: AppColors.inkMuted),
        counterText:  '',
        filled:       true,
        fillColor:    AppColors.creamSoft,
        prefixIcon:   icon != null ? Icon(icon, color: AppColors.inkMuted, size: 20) : null,
        suffixIcon:   suffixIcon,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}

// ─── Wave Clip ────────────────────────────────────────────────────────────────

class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 28);
    path.quadraticBezierTo(size.width * 0.25, size.height, size.width * 0.5, size.height - 16);
    path.quadraticBezierTo(size.width * 0.75, size.height - 32, size.width, size.height - 10);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override bool shouldReclip(covariant CustomClipper<Path> old) => false;
}

// ─── App Bar ──────────────────────────────────────────────────────────────────

/// Shared AppBar — warm cream background, ink border bottom, Fraunces title.
class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const AppBarWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showBack    = true,
    this.useGradient = false, // kept for compat; ignored in v3
  });
  final String  title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool showBack;
  final bool useGradient;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 2);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.pageBg,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.ink),
      ),
      leading: showBack
          ? Padding(
              padding: const EdgeInsets.only(left: 12),
              child: GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: AppColors.ink, width: 2),
                    boxShadow: AppShadows.pop,
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.arrow_back_ios_new, size: 13, color: AppColors.ink),
                    const SizedBox(width: 2),
                    Text('Back', style: AppText.body(12, color: AppColors.ink, w: FontWeight.w600)),
                  ]),
                ),
              ),
            )
          : null,
      title: Column(children: [
        Text(title, style: AppText.head(18, color: AppColors.ink)),
        if (subtitle != null)
          Text(subtitle!, style: AppText.body(12, color: AppColors.inkSub)),
      ]),
      centerTitle: true,
      actions: actions,
    );
  }
}

/// Warm cream page-level header — ink border bottom, Fraunces title, ink back pill.
class RfPageHeader extends StatelessWidget {
  const RfPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.bottom,
    this.showBack       = true,
    this.onBack,
    this.backgroundColor = AppColors.pageBg,
  });
  final String   title;
  final String?  subtitle;
  final Widget?  trailing;
  final Widget?  bottom;
  final bool     showBack;
  final VoidCallback? onBack;
  final Color    backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(children: [
                // Back pill
                if (showBack)
                  GestureDetector(
                    onTap: onBack ?? () => Navigator.maybePop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: AppColors.ink, width: 2),
                        boxShadow: AppShadows.pop,
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.arrow_back_ios_new, size: 12, color: AppColors.ink),
                        const SizedBox(width: 4),
                        Text('Back', style: AppText.body(12, color: AppColors.ink, w: FontWeight.w600)),
                      ]),
                    ),
                  )
                else
                  const SizedBox(width: 80),
                // Title
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title,
                            style: AppText.head(19, color: AppColors.ink),
                            textAlign: TextAlign.center),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(subtitle!,
                              style: AppText.body(12, color: AppColors.inkSub),
                              textAlign: TextAlign.center),
                        ],
                      ],
                    ),
                  ),
                ),
                // Trailing
                if (trailing != null) trailing! else const SizedBox(width: 80),
              ]),
            ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: bottom!,
              ),
            Container(height: 2, color: AppColors.ink),
          ],
        ),
      ),
    );
  }
}

/// Full-bleed gradient page header with wave clip — kept for legacy screens.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.bottom,
    this.gradient = AppGradients.hero,
  });
  final String   title;
  final String?  subtitle;
  final Widget?  leading;
  final Widget?  trailing;
  final Widget?  bottom;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _BottomWaveClipper(),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, bottom != null ? 28 : 40),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (leading != null) leading!
                else GestureDetector(
                  onTap: () => Navigator.maybePop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white),
                  ),
                ),
                const Spacer(),
                if (trailing != null) trailing!,
              ]),
              const SizedBox(height: 18),
              Text(title, style: AppText.head(26, color: Colors.white)),
              if (subtitle != null) ...[
                const SizedBox(height: 5),
                Text(subtitle!, style: AppText.body(14, color: Colors.white.withOpacity(0.80))),
              ],
              if (bottom != null) ...[
                const SizedBox(height: 18),
                bottom!,
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

// ─── Gamified XP / Progress Bar ───────────────────────────────────────────────

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.fraction,
    this.color    = AppColors.leaf,
    this.bgColor  = AppColors.creamSoft,
    this.height   = 12.0,
    this.showGlow = false,
  });
  final double fraction;
  final Color  color;
  final Color  bgColor;
  final double height;
  final bool   showGlow;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, constraints) {
      final w      = constraints.maxWidth;
      final filled = w * fraction.clamp(0.0, 1.0);
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(height),
          border: Border.all(color: AppColors.ink.withOpacity(0.15), width: 1),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            width: filled,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(height),
            ),
          ),
        ),
      );
    });
  }
}

/// Small stat badge — XP count, streak count, etc.
class AppStatBadge extends StatelessWidget {
  const AppStatBadge({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.color = AppColors.primary,
    this.bg,
  });
  final String  value;
  final String  label;
  final IconData icon;
  final Color   color;
  final Color?  bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg ?? color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.ink, width: 2),
        boxShadow: AppShadows.pop,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(value, style: AppText.head(16, color: color)),
        Text(label, style: AppText.body(10, color: color.withOpacity(0.75))),
      ]),
    );
  }
}
