import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';

/// Shared Google sign-in button used on both the Sign In and Sign Up screens.
class GoogleSignInBtn extends StatelessWidget {
  const GoogleSignInBtn({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.border, width: 1.4),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF4285F4),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.g_mobiledata_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Text(label, style: AppText.head(15)),
        ]),
      ),
    );
  }
}
