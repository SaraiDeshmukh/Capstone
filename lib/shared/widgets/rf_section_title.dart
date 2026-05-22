import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';

/// Section heading pill used in scrollable activity lists.
class RfSectionTitle extends StatelessWidget {
  const RfSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 14),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.purple, AppColors.purpleDark],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.full),
            boxShadow: AppShadows.glow(AppColors.purple),
          ),
          child: Text(
            title,
            style: AppText.head(14, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: AppColors.border)),
      ]),
    );
  }
}
