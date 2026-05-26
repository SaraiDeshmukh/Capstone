import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';

/// Tappable activity card — neo-brutalist style.
/// card-pop border + pop shadow, icon box with ink border, time/XP chips,
/// primary arrow circle.
class RfActivityCard extends StatefulWidget {
  const RfActivityCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.color,
    this.icon,
    this.onTap,
    this.completionCount = 0,
    this.minuteLabel,
    this.xpLabel,
    this.isHot = false,
  });

  final String     title;
  final String     subtitle;
  final Color      color;
  final IconData?  icon;
  final VoidCallback? onTap;
  final int        completionCount;
  final String?    minuteLabel;
  final String?    xpLabel;
  final bool       isHot;

  @override
  State<RfActivityCard> createState() => _RfActivityCardState();
}

class _RfActivityCardState extends State<RfActivityCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 80));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final done = widget.completionCount > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        onTapDown:   (_) => setState(() => _pressed = true),
        onTapUp:     (_) { setState(() => _pressed = false); widget.onTap?.call(); },
        onTapCancel: ()  => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
          child: Semantics(
            label: '${widget.title}. ${widget.subtitle}',
            button: true,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // ── Card body ───────────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.xl2),
                    border: Border.all(color: AppColors.ink, width: 2),
                    boxShadow: _pressed ? null : AppShadows.popLg,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [

                      // ── Icon box — cream-soft bg + ink border + pop shadow ──
                      if (widget.icon != null) ...[
                        Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.creamSoft,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.ink, width: 2),
                            boxShadow: AppShadows.pop,
                          ),
                          child: Icon(widget.icon,
                              color: AppColors.ink, size: 22),
                        ),
                        const SizedBox(width: 14),
                      ],

                      // ── Title + subtitle + badges ───────────────────────
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Expanded(
                                child: Text(
                                  widget.title,
                                  style: AppText.head(16,
                                      color: AppColors.ink,
                                      w: FontWeight.w800),
                                ),
                              ),
                              if (widget.isHot) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.berry,
                                    borderRadius: BorderRadius.circular(
                                        AppRadius.full),
                                    border: Border.all(
                                        color: AppColors.ink, width: 1.5),
                                  ),
                                  child: Text('HOT',
                                      style: AppText.head(9,
                                          color: Colors.white,
                                          w: FontWeight.w800)),
                                ),
                              ],
                            ]),
                            const SizedBox(height: 3),
                            Text(
                              widget.subtitle,
                              style: AppText.body(12,
                                  color: AppColors.inkSub),
                            ),
                            if (widget.minuteLabel != null ||
                                widget.xpLabel != null) ...[
                              const SizedBox(height: 8),
                              Row(children: [
                                if (widget.minuteLabel != null)
                                  _timeBadge(widget.minuteLabel!),
                                if (widget.minuteLabel != null &&
                                    widget.xpLabel != null)
                                  const SizedBox(width: 6),
                                if (widget.xpLabel != null)
                                  _xpBadge(widget.xpLabel!),
                              ]),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // ── Arrow circle — primary bg + ink border + pop shadow ─
                      Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(
                          color: done
                              ? AppColors.leaf
                              : AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.ink, width: 2),
                          boxShadow: AppShadows.pop,
                        ),
                        child: Icon(
                          done
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ]),
                  ),
                ),

                // ── Completion count badge ─────────────────────────────────
                if (done)
                  Positioned(
                    top: -8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.leaf,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: AppColors.ink, width: 1.5),
                        boxShadow: AppShadows.pop,
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.check_rounded,
                            size: 10, color: Colors.white),
                        const SizedBox(width: 3),
                        Text('${widget.completionCount}x',
                            style: AppText.head(10, color: Colors.white,
                                w: FontWeight.w700)),
                      ]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _timeBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.creamSoft,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.access_time_rounded,
            size: 11, color: AppColors.inkSub),
        const SizedBox(width: 3),
        Text(label, style: AppText.body(10,
            color: AppColors.ink, w: FontWeight.w600)),
      ]),
    );
  }

  Widget _xpBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.sun,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Text(label,
          style: AppText.head(10, color: AppColors.ink, w: FontWeight.w700)),
    );
  }
}
