import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/local/dyslexia_settings.dart';
import '../../../core/local/user_session.dart';
import '../../../core/theme/ds.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  // ── Sign-out with confirmation dialog ─────────────────────────────────────
  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
        backgroundColor: AppColors.surface,
        title: Text('Sign out?', style: AppText.head(18)),
        content: Text(
          'You will be taken back to the welcome screen.',
          style: AppText.body(14, color: AppColors.inkSub),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: AppText.head(14, color: AppColors.inkSub)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Sign out',
                style: AppText.head(14, color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<DyslexiaSettings>();
    final user     = FirebaseAuth.instance.currentUser;
    final name     = UserSession.studentName.isNotEmpty
        ? UserSession.studentName
        : 'Learner';

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: const AppBarWidget(title: 'Settings'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Account ────────────────────────────────────────────────────
            _SectionHeader('Account'),
            const SizedBox(height: 12),

            // Account card
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.soft,
              ),
              child: Column(children: [
                // Avatar + name row
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEDE9FE), Color(0xFFCCF5F2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'L',
                          style: AppText.head(22, color: AppColors.purple),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(name,
                            style: AppText.head(16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        Text(
                          user?.email ?? '',
                          style: AppText.body(13, color: AppColors.inkSub),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ]),
                    ),
                    // CEFR level pill
                    AppPill(
                      UserSession.cefrLevel,
                      bg: AppColors.purpleLight,
                      fg: AppColors.purple,
                      icon: Icons.military_tech_outlined,
                    ),
                  ]),
                ),
                const Divider(height: 1, color: AppColors.border),
                // Sign out row
                InkWell(
                  onTap: () => _confirmSignOut(context),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(AppRadius.lg),
                    bottomRight: Radius.circular(AppRadius.lg),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    child: Row(children: [
                      const AppIconBox(Icons.logout_rounded,
                          color: AppColors.error, size: 18, padding: 9),
                      const SizedBox(width: 14),
                      Text('Sign out',
                          style: AppText.head(15, color: AppColors.error)),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: AppColors.inkMuted),
                    ]),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 32),

            // ── Accessibility ─────────────────────────────────────────────
            _SectionHeader('Accessibility'),
            const SizedBox(height: 12),

            // Dyslexia mode card
            _ToggleCard(
              icon: Icons.text_fields_rounded,
              iconColor: AppColors.purple,
              title: 'Dyslexia Friendly Mode',
              subtitle:
                  'Lexend font · 19 px · 1.7 line height · wider letter spacing · narrow reading columns',
              value: settings.dyslexiaMode,
              onChanged: (v) => settings.setDyslexiaMode(v),
            ),

            // Reading ruler — only shown when dyslexia mode is on
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeInOut,
              child: settings.dyslexiaMode
                  ? Column(children: [
                      const SizedBox(height: 10),
                      // Indent the sub-option to signal it is a child setting.
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: _ToggleCard(
                          icon: Icons.horizontal_rule_rounded,
                          iconColor: AppColors.teal,
                          title: 'Reading Ruler',
                          subtitle:
                              'Highlights your active reading line in activities. Drag it to follow along.',
                          value: settings.rulerEnabled,
                          onChanged: (v) => settings.setRulerEnabled(v),
                          accent: AppColors.teal,
                        ),
                      ),
                    ])
                  : const SizedBox.shrink(),
            ),

            const SizedBox(height: 32),

            // ── How dyslexia mode helps ───────────────────────────────────
            if (settings.dyslexiaMode) ...[
              _SectionHeader('What changed'),
              const SizedBox(height: 12),
              _InfoRow(
                  Icons.font_download_outlined,
                  AppColors.purple,
                  'Lexend font',
                  'Designed to reduce visual stress and improve reading fluency.'),
              _InfoRow(
                  Icons.format_size_rounded,
                  AppColors.pink,
                  '19 px body text',
                  'Larger reading size reduces eye strain across all passages.'),
              _InfoRow(
                  Icons.format_line_spacing_rounded,
                  AppColors.teal,
                  '1.7 line height',
                  'More breathing room between lines prevents crowding.'),
              _InfoRow(
                  Icons.space_bar_rounded,
                  AppColors.gold,
                  'Wider letter spacing',
                  'Letters are easier to distinguish and less likely to swap.'),
              _InfoRow(
                  Icons.width_normal_rounded,
                  AppColors.purple,
                  'Narrow reading columns',
                  'Shorter lines reduce the distance your eyes travel per line.'),
              const SizedBox(height: 16),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─── Private micro-widgets ────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: AppText.head(13,
            color: AppColors.inkMuted, w: FontWeight.w600),
      );
}

class _ToggleCard extends StatelessWidget {
  const _ToggleCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.accent,
  });
  final IconData icon;
  final Color    iconColor;
  final String   title, subtitle;
  final bool     value;
  final ValueChanged<bool> onChanged;
  final Color?   accent;

  @override
  Widget build(BuildContext context) {
    final activeColor = accent ?? AppColors.purple;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
        border: value
            ? Border.all(
                color: activeColor.withOpacity(0.35), width: 1.4)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AppIconBox(icon,
              color: value ? activeColor : AppColors.inkMuted,
              size: 20,
              padding: 10),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(title, style: AppText.head(15)),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: AppText.body(13, color: AppColors.inkSub)),
            ]),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: activeColor,
          ),
        ]),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(
      this.icon, this.color, this.title, this.desc);
  final IconData icon;
  final Color    color;
  final String   title, desc;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: AppShadows.soft,
          ),
          child: Row(children: [
            AppIconBox(icon, color: color, size: 18, padding: 9),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title, style: AppText.head(14)),
                const SizedBox(height: 2),
                Text(desc,
                    style: AppText.body(12, color: AppColors.inkSub)),
              ]),
            ),
          ]),
        ),
      );
}
