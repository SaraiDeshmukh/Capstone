import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';

/// Colored pill section heading — neo-brutalist style.
/// Ink border + solid flat shadow.
class RfSectionTitle extends StatelessWidget {
  const RfSectionTitle(
    this.title, {
    super.key,
    this.color,
    this.icon,
    this.emoji,
  });

  final String   title;
  final Color?   color;
  final IconData? icon;
  final String?  emoji;

  @override
  Widget build(BuildContext context) {
    final bg     = color ?? AppColors.sun;
    final isDark = bg.computeLuminance() < 0.45;
    final fg     = isDark ? Colors.white : AppColors.ink;

    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(color: AppColors.ink, width: 2),
            boxShadow: AppShadows.pop,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (emoji != null) ...[
              Text(emoji!, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 7),
            ] else if (icon != null) ...[
              Icon(icon!, size: 15, color: fg),
              const SizedBox(width: 7),
            ],
            Text(title, style: AppText.head(14, color: fg, w: FontWeight.w800)),
          ]),
        ),
      ]),
    );
  }
}
