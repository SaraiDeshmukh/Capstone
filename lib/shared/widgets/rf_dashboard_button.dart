import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';

/// Full-width gradient nav card used on the Learning Dashboard.
class RfDashboardButton extends StatelessWidget {
  const RfDashboardButton({
    super.key,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
    this.icon,
  });

  final String   title;
  final String   subtitle;
  final Gradient gradient;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$title. $subtitle',
      button: true,
      child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.card,
        ),
        child: Row(children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,    style: AppText.head(16, color: Colors.white)),
              const SizedBox(height: 4),
              Text(subtitle, style: AppText.body(13, color: Colors.white.withOpacity(0.85))),
            ]),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.20),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 15),
          ),
        ]),
      ),
    ),
    ); // end Semantics
  }
}
