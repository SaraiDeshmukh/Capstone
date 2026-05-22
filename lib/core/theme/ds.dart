/// ReadFlow Design System
/// ─────────────────────────────────────────────────────────────────────────────
/// Single source of truth for every colour, radius, shadow, and text style.
/// Import this file in any screen:
///   import 'package:first_app/core/theme/ds.dart';
/// ─────────────────────────────────────────────────────────────────────────────
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInputFormatter, FilteringTextInputFormatter;
import 'package:google_fonts/google_fonts.dart';

// Re-export so screens that import only ds.dart still get these types.
export 'package:flutter/services.dart' show TextInputFormatter, FilteringTextInputFormatter;

// ─── Colour Palette ───────────────────────────────────────────────────────────

class AppColors {
  AppColors._();

  // Page backgrounds
  static const Color pageBg       = Color(0xFFF3EFFF); // soft lavender
  static const Color surface      = Color(0xFFFFFFFF);

  // Brand
  static const Color purple       = Color(0xFF9B5DE5);
  static const Color purpleDark   = Color(0xFF7C3AED);
  static const Color purpleLight  = Color(0xFFEDE9FE);
  static const Color teal         = Color(0xFF2EC4B6);
  static const Color tealLight    = Color(0xFFCCF5F2);
  static const Color pink         = Color(0xFFFF6BAE);
  static const Color pinkLight    = Color(0xFFFFE0F2);
  static const Color gold         = Color(0xFFF59E0B);
  static const Color goldLight    = Color(0xFFFEF3C7);

  // Semantic
  static const Color success      = Color(0xFF22C55E);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color error        = Color(0xFFEF4444);
  static const Color errorLight   = Color(0xFFFEE2E2);
  static const Color warning      = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);

  // Text
  static const Color ink          = Color(0xFF1E1B4B);
  static const Color inkSub       = Color(0xFF6B7280);
  static const Color inkMuted     = Color(0xFF9CA3AF);

  // Border
  static const Color border       = Color(0xFFE9E4F9);
  static const Color borderLight  = Color(0xFFF3F4F6);
}

// ─── Radius Scale ─────────────────────────────────────────────────────────────

class AppRadius {
  AppRadius._();
  static const double xs   =  8;
  static const double sm   = 12;
  static const double md   = 16;
  static const double lg   = 22;
  static const double xl   = 28;
  static const double full = 999;
}

// ─── Shadow Scale ─────────────────────────────────────────────────────────────

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get card => [
    BoxShadow(color: AppColors.purple.withOpacity(0.10), blurRadius: 24, offset: const Offset(0, 8)),
    BoxShadow(color: Colors.black.withOpacity(0.04),     blurRadius:  6, offset: const Offset(0, 2)),
  ];

  static List<BoxShadow> get soft => [
    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4)),
  ];

  static List<BoxShadow> glow(Color c) => [
    BoxShadow(color: c.withOpacity(0.38), blurRadius: 22, spreadRadius: 2),
    BoxShadow(color: c.withOpacity(0.18), blurRadius: 40, spreadRadius: 6),
  ];
}

// ─── Typography ───────────────────────────────────────────────────────────────
// Plus Jakarta Sans — geometric, modern headings (not dyslexia-hostile).
// Lexend             — scientifically designed to reduce visual stress; ideal
//                      for all body copy in a reading-focused app.

class AppText {
  AppText._();

  /// Headings, labels, UI chrome.
  static TextStyle head(
    double size, {
    Color color   = AppColors.ink,
    FontWeight w  = FontWeight.w700,
    double? height,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size, fontWeight: w, color: color,
        letterSpacing: -0.2, height: height ?? 1.25,
      );

  /// Body copy, descriptions.
  static TextStyle body(
    double size, {
    Color color  = AppColors.ink,
    FontWeight w = FontWeight.w400,
    double? height,
  }) =>
      GoogleFonts.lexend(
        fontSize: size, fontWeight: w, color: color,
        letterSpacing: 0.25, height: height ?? 1.60,
      );

  /// Reading passages — maximum dyslexia-friendly spacing.
  static TextStyle passage(double size) =>
      GoogleFonts.lexend(
        fontSize: size, fontWeight: FontWeight.w500, color: AppColors.ink,
        letterSpacing: 0.80, height: 1.90, wordSpacing: 5,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// REUSABLE MICRO-WIDGETS
// These are thin, composable primitives used across every screen.
// ─────────────────────────────────────────────────────────────────────────────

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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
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
    this.color   = AppColors.purple,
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
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, color: color, size: size),
    );
  }
}

/// Full-width primary button with gradient background.
class AppPrimaryBtn extends StatelessWidget {
  const AppPrimaryBtn({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = AppColors.purple,
    this.loading = false,
  });
  final String    label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color     color;
  final bool      loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color.withOpacity(0.5),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 17),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
        child: loading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                Text(label, style: AppText.head(16, color: Colors.white)),
              ]),
      ),
    );
  }
}

/// Full-width outlined secondary button.
class AppOutlineBtn extends StatelessWidget {
  const AppOutlineBtn({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = AppColors.purple,
  });
  final String    label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color     color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 1.6),
          padding: const EdgeInsets.symmetric(vertical: 17),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 7)],
          Text(label, style: AppText.head(16, color: color)),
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
        fillColor:    AppColors.surface,
        prefixIcon:   icon != null ? Icon(icon, color: AppColors.inkMuted, size: 20) : null,
        suffixIcon:   suffixIcon,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.purple, width: 1.8),
        ),
      ),
    );
  }
}

/// White card with consistent shadow + radius.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color   = AppColors.surface,
    this.borderColor,
    this.useSoftShadow = false,
  });
  final Widget  child;
  final EdgeInsets padding;
  final Color   color;
  final Color?  borderColor;
  final bool    useSoftShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: borderColor != null ? Border.all(color: borderColor!, width: 1.4) : null,
        boxShadow: useSoftShadow ? AppShadows.soft : AppShadows.card,
      ),
      child: child,
    );
  }
}

/// Shared transparent AppBar — consistent across every screen.
class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const AppBarWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showBack = true,
  });
  final String  title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool showBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor:       Colors.transparent,
      elevation:             0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: showBack
          ? Padding(
              padding: const EdgeInsets.only(left: 12),
              child: GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    boxShadow: AppShadows.soft,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.ink),
                ),
              ),
            )
          : null,
      title: Column(children: [
        Text(title, style: AppText.head(18)),
        if (subtitle != null)
          Text(subtitle!, style: AppText.body(12, color: AppColors.inkSub)),
      ]),
      centerTitle: true,
      actions: actions,
    );
  }
}

