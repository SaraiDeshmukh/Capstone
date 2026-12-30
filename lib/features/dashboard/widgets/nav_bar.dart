import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';

/// The bar at the bottom. Every button always shows its name.
class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  static const _items = [
    ('Home', Icons.home_rounded, AppColors.sun),
    ('Activities', Icons.extension_rounded, AppColors.leaf),
    ('Progress', Icons.bar_chart_rounded, AppColors.sky),
    ('Badges', Icons.emoji_events_rounded, AppColors.orange),
    ('Profile', Icons.person_rounded, AppColors.lilac),
  ];

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: const Border(top: BorderSide(color: AppColors.ink, width: 2)),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 72,
        child: PageWidth(
          child: Row(
            children: [
              for (final (i, (label, icon, color)) in _items.indexed)
                Expanded(
                  child: Pressable(
                    label: label,
                    selected: i == selected,
                    onTap: () => onSelect(i),
                    builder:
                        (_, __) => Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 54,
                              height: 34,
                              decoration: BoxDecoration(
                                color:
                                    i == selected ? color : Colors.transparent,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                                border: Border.all(
                                  color:
                                      i == selected
                                          ? AppColors.ink
                                          : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Icon(icon, size: 24, color: AppColors.ink),
                            ),
                            const SizedBox(height: 3),
                            Padding(
                              // A gap between the names on a narrow phone.
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  label,
                                  style: AppText.fine(
                                    14.5,
                                    color: AppColors.ink,
                                    w:
                                        i == selected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
