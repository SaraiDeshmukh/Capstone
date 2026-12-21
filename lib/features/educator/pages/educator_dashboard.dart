import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/local/user_session.dart';
import '../../../core/services/class_code_service.dart';
import '../../../core/theme/ds.dart';
import '../../activity/pages/activitiespage.dart';
import '../../progress/pages/progress_report.dart';
import '../../settings/pages/settings_page.dart';
import '../widgets/educator_guide.dart';

// ─────────────────────────────────────────────────────────────────────────────
// EducatorDashboard
//
// Shows the teacher their class code with ways to share it, setup steps, a
// class overview, a live list of enrolled students, teaching tools and help.
// Tapping a student opens a bottom sheet with their recent activity history.
// ─────────────────────────────────────────────────────────────────────────────

class EducatorDashboard extends StatefulWidget {
  const EducatorDashboard({super.key});

  @override
  State<EducatorDashboard> createState() => _EducatorDashboardState();
}

typedef _StudentDoc = QueryDocumentSnapshot<Map<String, dynamic>>;

enum _SortBy {
  name('Name'),
  level('Level'),
  lastSeen('Last active');

  const _SortBy(this.label);
  final String label;
}

class _EducatorDashboardState extends State<EducatorDashboard> {
  String? _classCode;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _students;
  _SortBy _sortBy = _SortBy.name;
  bool    _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCode();
  }

  Future<void> _loadCode() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() { _loading = false; _error = 'Not signed in.'; });
      return;
    }
    try {
      // Try a read-only lookup first so we never risk generating a new code
      // on a user who already has one.  Fall back to registerAsTeacher only
      // when no code exists yet (first-time setup).
      String? code = await ClassCodeService.getMyCode(uid);
      code ??= await ClassCodeService.registerAsTeacher(uid);
      if (mounted) {
        UserSession.setRoleLocal('teacher');
        UserSession.setClassCodeLocal(code);
        setState(() {
          _classCode = code;
          _students  = ClassCodeService.watchStudents(code!);
          _loading   = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
    }
  }

  // ── UI helpers ──────────────────────────────────────────────────────────────

  void _copy(String text, String confirmation) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(confirmation),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  void _showStudentDetail(
      BuildContext ctx, String uid, String name, String level) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StudentDetailSheet(
        uid: uid,
        name: name,
        level: level,
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(
        title: 'Educator Dashboard',
        showBack: Navigator.canPop(context),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _errorView()
              : _body(),
    );
  }

  Widget _errorView() => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text('Something went wrong', style: AppText.head(16)),
            const SizedBox(height: 6),
            Text(_error!, style: AppText.body(13, color: AppColors.inkSub), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _loadCode, child: const Text('Retry')),
          ]),
        ),
      );

  Widget _body() {
    final code = _classCode!;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Class code card ────────────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF4C46C8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.card,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Text('Your Class Code', style: AppText.body(13, color: Colors.white70)),
            ]),
            const SizedBox(height: 16),
            // The code itself — large, spaced, monospaced
            Row(children: [
              Expanded(
                child: Text(
                  _formatCode(code),
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 8,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: 'Copy class code',
                child: GestureDetector(
                onTap: () => _copy(code, 'Class code copied.'),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(Icons.copy_rounded, color: Colors.white, size: 22),
                ),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Text(
              'Share this code with your students so they can join your class.',
              style: AppText.body(14, color: Colors.white, height: 1.45),
            ),
            const SizedBox(height: 16),
            InviteButtons(code: code, onCopy: _copy),
          ]),
        ),

        const SizedBox(height: 28),

        // ── Live student list ──────────────────────────────────────────────────
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _students,
          builder: (ctx, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snap.hasError) {
              return _listError(snap.error.toString());
            }

            final docs = snap.data?.docs ?? [];
            return docs.isEmpty ? const GettingStartedCard() : _classList(docs);
          },
        ),

        const SizedBox(height: 28),
        Text('Teaching tools', style: AppText.head(17)),
        const SizedBox(height: 12),
        TeachingTools(
          onActivities: () => _open(const ActivitiesPage()),
          onSettings:   () => _open(const SettingsPage()),
        ),

        const SizedBox(height: 28),
        Text('Help', style: AppText.head(17)),
        const SizedBox(height: 12),
        const EducatorHelp(),

        const SizedBox(height: 32),
      ]),
    );
  }

  // ── Student list ────────────────────────────────────────────────────────────

  static String _nameOf(_StudentDoc doc) =>
      (doc.data()['userName'] as String?) ?? 'Unknown';
  static String _levelOf(_StudentDoc doc) =>
      (doc.data()['cefrLevel'] as String?) ?? 'A1';
  static Timestamp? _lastSeenOf(_StudentDoc doc) =>
      doc.data()['lastSeen'] as Timestamp?;

  Widget _classList(List<_StudentDoc> docs) {
    int byName(_StudentDoc a, _StudentDoc b) =>
        _nameOf(a).toLowerCase().compareTo(_nameOf(b).toLowerCase());
    final sorted = [...docs]..sort((a, b) {
        final order = switch (_sortBy) {
          _SortBy.name  => 0,
          _SortBy.level => _levelOf(a).compareTo(_levelOf(b)),
          // Most recent first; never-seen students last.
          _SortBy.lastSeen => (_lastSeenOf(b)?.millisecondsSinceEpoch ?? 0)
              .compareTo(_lastSeenOf(a)?.millisecondsSinceEpoch ?? 0),
        };
        return order != 0 ? order : byName(a, b);
      });

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClassOverview(
        levels:   docs.map(_levelOf).toList(),
        lastSeen: docs.map((d) => _lastSeenOf(d)?.toDate()).toList(),
        now:      DateTime.now(),
      ),
      const SizedBox(height: 28),
      Row(children: [
        Expanded(child: Text('Your students', style: AppText.head(17))),
        DropdownButton<_SortBy>(
          value: _sortBy,
          underline: const SizedBox.shrink(),
          dropdownColor: AppColors.surface,
          style: AppText.body(14),
          items: [
            for (final s in _SortBy.values)
              DropdownMenuItem(value: s, child: Text('Sort: ${s.label}')),
          ],
          onChanged: (s) => setState(() => _sortBy = s ?? _sortBy),
        ),
      ]),
      Text(
        'Tap a student to see their progress and full report.',
        style: AppText.body(13, color: AppColors.inkSub),
      ),
      const SizedBox(height: 14),
      for (final doc in sorted)
        _StudentCard(
          uid:      doc.id,
          name:     _nameOf(doc),
          level:    _levelOf(doc),
          lastSeen: _lastSeenOf(doc),
          onTap: () => _showStudentDetail(
              context, doc.id, _nameOf(doc), _levelOf(doc)),
        ),
    ]);
  }

  Widget _listError(String msg) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Text('Error loading students: $msg',
            style: AppText.body(13, color: AppColors.error)),
      );

  /// Inserts a space in the middle for readability: ABCDEF → ABC DEF
  String _formatCode(String code) =>
      code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;
}

// ─────────────────────────────────────────────────────────────────────────────
// Student card
// ─────────────────────────────────────────────────────────────────────────────

class _StudentCard extends StatelessWidget {
  const _StudentCard({
    required this.uid,
    required this.name,
    required this.level,
    required this.lastSeen,
    required this.onTap,
  });

  final String     uid;
  final String     name;
  final String     level;
  final Timestamp? lastSeen;
  final VoidCallback onTap;

  String get _lastSeenLabel {
    if (lastSeen == null) return 'Never seen';
    final dt  = lastSeen!.toDate();
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 2)  return 'Just now';
    if (diff.inHours   < 1)  return '${diff.inMinutes}m ago';
    if (diff.inHours   < 24) return '${diff.inHours}h ago';
    if (diff.inDays    < 7)  return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.grey.withOpacity(0.12)),
          boxShadow: AppShadows.soft,
        ),
        child: Row(children: [
          // Avatar
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.purpleLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(initial, style: AppText.head(18, color: AppColors.purple)),
            ),
          ),
          const SizedBox(width: 14),
          // Name + last seen
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: AppText.head(15)),
              const SizedBox(height: 2),
              Text(_lastSeenLabel, style: AppText.body(12, color: AppColors.inkMuted)),
            ]),
          ),
          // CEFR level badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.purpleLight,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(level, style: AppText.head(12, color: AppColors.purple)),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, color: AppColors.inkMuted, size: 20),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Student detail bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _StudentDetailSheet extends StatefulWidget {
  const _StudentDetailSheet({
    required this.uid,
    required this.name,
    required this.level,
  });

  final String uid;
  final String name;
  final String level;

  @override
  State<_StudentDetailSheet> createState() => _StudentDetailSheetState();
}

class _StudentDetailSheetState extends State<_StudentDetailSheet> {
  List<Map<String, dynamic>>? _records;
  StudentSummary?             _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final records = await ClassCodeService.getStudentProgress(widget.uid);
    final summary = await ClassCodeService.getStudentSummary(widget.uid);
    if (mounted) setState(() { _records = records; _summary = summary; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize:     0.40,
      maxChildSize:     0.95,
      builder: (_, ctrl) => Container(
        decoration: BoxDecoration(
          color: AppColors.pageBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(children: [
          // Drag handle
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.purpleLight,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?',
                    style: AppText.head(20, color: AppColors.purple),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.name, style: AppText.head(17)),
                Text('CEFR Level ${widget.level}',
                    style: AppText.body(13, color: AppColors.inkSub)),
              ])),
              // ── Full report button ───────────────────────────────────────
              GestureDetector(
                onTap: () {
                  Navigator.pop(context); // close sheet first
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProgressReportPage(
                        targetUid:  widget.uid,
                        targetName: widget.name,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFF4C46C8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.bar_chart_rounded, size: 15, color: Colors.white),
                    const SizedBox(width: 6),
                    Text('Full Report', style: AppText.body(12, color: Colors.white, w: FontWeight.w600)),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // Summary chips
          if (_summary != null && !_loading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                _SumChip(
                  label: 'Activities',
                  value: '${_summary!.totalActivities}',
                  icon: Icons.gamepad_outlined,
                  color: AppColors.purple,
                ),
                const SizedBox(width: 10),
                _SumChip(
                  label: 'Avg Accuracy',
                  value: _summary!.accuracyPct,
                  icon: Icons.track_changes_rounded,
                  color: AppColors.teal,
                ),
                if (_summary!.levels.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  _SumChip(
                    label: 'Levels',
                    value: _summary!.levels.join(', '),
                    icon: Icons.military_tech_outlined,
                    color: AppColors.gold,
                  ),
                ],
              ]),
            ),

          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey.withOpacity(0.12)),
          const SizedBox(height: 8),

          // Activity list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _records == null || _records!.isEmpty
                    ? Center(
                        child: Text('No activity yet.',
                            style: AppText.body(14, color: AppColors.inkMuted)),
                      )
                    : ListView.builder(
                        controller: ctrl,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        itemCount: _records!.length,
                        itemBuilder: (_, i) => _ActivityRow(_records![i]),
                      ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Micro-widgets used only in this file
// ─────────────────────────────────────────────────────────────────────────────

class _SumChip extends StatelessWidget {
  const _SumChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String   label, value;
  final IconData icon;
  final Color    color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.09),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: color.withOpacity(0.18)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(height: 4),
          Text(value, style: AppText.head(14, color: color)),
          Text(label,  style: AppText.body(10, color: color.withOpacity(0.7))),
        ]),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow(this.data);
  final Map<String, dynamic> data;

  String _timeAgo(dynamic ts) {
    if (ts == null) return '';
    final dt  = ts is Timestamp ? ts.toDate() : DateTime.tryParse(ts.toString());
    if (dt == null) return '';
    final d   = DateTime.now().difference(dt);
    if (d.inMinutes < 2)  return 'just now';
    if (d.inHours   < 1)  return '${d.inMinutes}m ago';
    if (d.inHours   < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final activity = (data['activity'] as String?) ?? 'Activity';
    final accuracy = ((data['accuracy'] as num?)?.toDouble() ?? 0.0);
    final pct      = (accuracy * 100).round();
    final level    = (data['level'] as String?) ?? '';
    final wpm      = (data['wpm']   as num?)?.toInt() ?? 0;
    final ts       = data['timestamp'];

    final Color accentColor = pct >= 80
        ? AppColors.success
        : pct >= 50
            ? AppColors.gold
            : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: Colors.grey.withOpacity(0.10)),
      ),
      child: Row(children: [
        // Accuracy ring
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.10),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text('$pct%',
                style: AppText.head(11, color: accentColor)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(activity, style: AppText.head(13)),
          const SizedBox(height: 2),
          Text(
            [if (level.isNotEmpty) level, if (wpm > 0) '$wpm wpm', _timeAgo(ts)]
                .where((s) => s.isNotEmpty)
                .join(' · '),
            style: AppText.body(11, color: AppColors.inkMuted),
          ),
        ])),
      ]),
    );
  }
}
