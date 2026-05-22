import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';

/// Tappable activity card used throughout the Activities page.
///
/// [completionCount] — if > 0, a small "✓ N×" badge is rendered in the
/// top-right corner so learners can see how many times they've practised.
class RfActivityCard extends StatelessWidget {
  const RfActivityCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.color,
    this.icon,
    this.onTap,
    this.completionCount = 0,
  });

  final String   title;
  final String   subtitle;
  final Color    color;
  final IconData? icon;
  final VoidCallback? onTap;
  final int      completionCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.30), blurRadius: 14, offset: const Offset(0, 5)),
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2)),
            ],
          ),
          child: Semantics(
            label: '$title. $subtitle',
            button: true,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                splashColor: Colors.white.withOpacity(0.12),
                highlightColor: Colors.white.withOpacity(0.06),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                  child: Row(children: [
                    if (icon != null) ...[
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.28),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(icon, color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          title,
                          style: AppText.head(16, color: Colors.white),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          subtitle,
                          style: AppText.body(13,
                              color: Colors.white.withOpacity(0.85),
                              height: 1.5),
                        ),
                      ]),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 13),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),

        // ── Completion badge ────────────────────────────────────────────────
        if (completionCount > 0)
          Positioned(
            top: 2,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.full),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.check_circle_rounded, size: 11, color: Color(0xFF22C55E)),
                const SizedBox(width: 3),
                Text(
                  '${completionCount}×',
                  style: AppText.head(11, color: const Color(0xFF1E1B4B)),
                ),
              ]),
            ),
          ),
      ],
    );
  }
}
