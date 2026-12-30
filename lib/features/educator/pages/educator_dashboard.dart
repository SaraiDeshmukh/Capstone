import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/local/user_session.dart';
import '../../../core/services/class_code_service.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/flo.dart';
import '../../activity/pages/activitiespage.dart';
import '../../progress/pages/progress_report.dart';
import '../../progress/widgets/progress_parts.dart';
import '../../settings/pages/settings_page.dart';
import '../widgets/educator_guide.dart';

/// A child in the class, as shown to the teacher.
class ClassStudent {
  const ClassStudent({
    required this.uid,
    required this.name,
    required this.level,
    this.lastSeen,
    this.games = 0,
    this.streak = 0,
  });
  final String uid;
  final String name;
  final String level;
  final DateTime? lastSeen;
  final int games;
  final int streak;

  factory ClassStudent.from(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final stats = data['stats'] is Map ? data['stats'] as Map : const {};
    return ClassStudent(
      uid: doc.id,
      name: data['userName'] as String? ?? 'No name yet',
      level: data['cefrLevel'] as String? ?? 'A1',
      lastSeen: (data['lastSeen'] as Timestamp?)?.toDate(),
      games: (stats['rounds'] as num?)?.toInt() ?? 0,
      streak: (stats['streak'] as num?)?.toInt() ?? 0,
    );
  }

  bool awayFor(int days, DateTime now) =>
      lastSeen == null || now.difference(lastSeen!).inDays >= days;
}

/// The teacher's home page: the class code, the students, and help.
class EducatorDashboard extends StatefulWidget {
  const EducatorDashboard({super.key});

  @override
  State<EducatorDashboard> createState() => _EducatorDashboardState();
}

class _EducatorDashboardState extends State<EducatorDashboard> {
  String? _code;
  Stream<List<ClassStudent>>? _students;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    final uid = UserSession.uid;
    try {
      if (uid == null) throw StateError('Nobody is signed in');
      final code =
          await ClassCodeService.getMyCode(uid) ??
          await ClassCodeService.registerAsTeacher(uid);
      if (!mounted) return;
      UserSession.setClassCodeLocal(code);
      setState(() {
        _code = code;
        _students = ClassCodeService.watchStudents(
          code,
        ).map((s) => s.docs.map(ClassStudent.from).toList());
      });
    } catch (e) {
      debugPrint('EducatorDashboard: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  void _copy(String text, String confirmation) {
    Clipboard.setData(ClipboardData(text: text));
    showNote(context, confirmation);
  }

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final name = context.watch<UserSession>().name;
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: PageHeader(
        'My class',
        showBack: false,
        trailing: RoundIconButton(
          Icons.settings_rounded,
          label: 'Settings',
          onTap: () => _open(const SettingsPage()),
        ),
      ),
      body:
          _failed
              ? PageScroll(
                max: 520,
                children: [
                  const NoteBox.problem(
                    'Your class could not be loaded. Check your internet '
                    'connection.',
                  ),
                  const SizedBox(height: 14),
                  AppButton(
                    'Try again',
                    icon: Icons.refresh_rounded,
                    onTap: _load,
                  ),
                ],
              )
              : _code == null
              ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
              : StreamBuilder<List<ClassStudent>>(
                stream: _students,
                builder:
                    (_, snap) => EducatorView(
                      teacher: name,
                      code: _code!,
                      students: snap.data,
                      failed: snap.hasError,
                      onCopy: _copy,
                      onOpen: _open,
                    ),
              ),
    );
  }
}

/// The page itself, without any loading. One column on a phone, two on a
/// laptop.
class EducatorView extends StatelessWidget {
  const EducatorView({
    super.key,
    required this.teacher,
    required this.code,
    required this.students,
    required this.onCopy,
    required this.onOpen,
    this.failed = false,
  });
  final String teacher;
  final String code;

  /// Null while they are loading.
  final List<ClassStudent>? students;
  final bool failed;
  final void Function(String text, String confirmation) onCopy;
  final void Function(Widget page) onOpen;

  @override
  Widget build(BuildContext context) {
    final list = students;
    final Widget classPart =
        failed
            ? const NoteBox.problem(
              'The list of students could not be loaded. Check your internet '
              'connection, then open this page again.',
            )
            : list == null
            ? const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
            : list.isEmpty
            ? const GettingStartedCard()
            : StudentList(students: list, onOpen: onOpen);
    final overview =
        list == null || list.isEmpty
            ? null
            : ClassOverview(
              levels: [for (final s in list) s.level],
              lastSeen: [for (final s in list) s.lastSeen],
              now: DateTime.now(),
            );
    final tools = TeachingTools(
      onActivities: () => onOpen(const ActivitiesPage()),
      onSettings: () => onOpen(const SettingsPage()),
    );
    final hello = _Hello(teacher: teacher, students: list);
    final codeCard = ClassCodeCard(code: code, onCopy: onCopy);

    return LayoutBuilder(
      builder: (_, box) {
        const gap = SizedBox(height: 26);
        if (box.maxWidth < 940) {
          return PageScroll(
            children: [
              hello,
              const SizedBox(height: 16),
              codeCard,
              gap,
              if (overview != null) ...[overview, gap],
              classPart,
              gap,
              const SectionTitle('Teaching tools'),
              tools,
              gap,
              const SectionTitle('Help'),
              const EducatorHelp(),
            ],
          );
        }
        return PageScroll(
          max: 1080,
          children: [
            hello,
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (overview != null) ...[overview, gap],
                      classPart,
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      codeCard,
                      gap,
                      const SectionTitle('Teaching tools'),
                      tools,
                      gap,
                      const SectionTitle('Help'),
                      const EducatorHelp(),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Hello extends StatelessWidget {
  const _Hello({required this.teacher, required this.students});
  final String teacher;
  final List<ClassStudent>? students;

  @override
  Widget build(BuildContext context) {
    final list = students ?? const <ClassStudent>[];
    final now = DateTime.now();
    final today =
        list
            .where(
              (s) => s.lastSeen != null && DateUtils.isSameDay(s.lastSeen, now),
            )
            .length;
    final line =
        list.isEmpty
            ? 'This is where your class will be.'
            : today == 0
            ? 'Nobody has read today yet.'
            : today == 1
            ? '1 child has been here today.'
            : '$today children have been here today.';
    return AppCard(
      color: AppColors.sky,
      padding: const EdgeInsets.fromLTRB(14, 12, 18, 12),
      child: Row(
        children: [
          const ExcludeSemantics(child: Flo(size: 84)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher.isEmpty ? 'Hello!' : 'Hello, $teacher!',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.head(28),
                ),
                const SizedBox(height: 2),
                Text(line, style: AppText.body(17, w: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _SortBy {
  name('Name'),
  level('Level'),
  lastSeen('Last here');

  const _SortBy(this.label);
  final String label;
}

class StudentList extends StatefulWidget {
  const StudentList({super.key, required this.students, required this.onOpen});
  final List<ClassStudent> students;
  final void Function(Widget page) onOpen;

  @override
  State<StudentList> createState() => _StudentListState();
}

class _StudentListState extends State<StudentList> {
  _SortBy _sortBy = _SortBy.name;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final sorted = [...widget.students]..sort((a, b) {
      final order = switch (_sortBy) {
        _SortBy.name => 0,
        _SortBy.level => a.level.compareTo(b.level),
        // Latest first. Children who were never seen come last.
        _SortBy.lastSeen => (b.lastSeen ?? DateTime(2000)).compareTo(
          a.lastSeen ?? DateTime(2000),
        ),
      };
      return order != 0
          ? order
          : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(
          'Your students',
          note: 'Tap a name to see skills, scores and reading speed.',
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final sort in _SortBy.values)
              Pressable(
                label: 'Sort by ${sort.label}',
                selected: sort == _sortBy,
                onTap: () => setState(() => _sortBy = sort),
                builder:
                    (_, pressed) => PopBox(
                      pressed: pressed,
                      depth: 3,
                      radius: AppRadius.full,
                      color:
                          sort == _sortBy ? AppColors.sun : AppColors.surface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      child: Text(
                        sort.label,
                        style: AppText.fine(
                          16,
                          color: AppColors.ink,
                          w: FontWeight.w800,
                        ),
                      ),
                    ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        for (final student in sorted) ...[
          _StudentCard(
            student,
            now: now,
            onTap:
                () => widget.onOpen(
                  ProgressReportPage(
                    targetUid: student.uid,
                    targetName: student.name,
                  ),
                ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard(this.student, {required this.now, required this.onTap});
  final ClassStudent student;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final seen = student.lastSeen;
    final away = student.awayFor(7, now);
    final here =
        seen == null
            ? 'Not here yet'
            : 'Last here ${shortDate(seen, now: now)}';
    final played =
        student.games == 0
            ? null
            : '${student.games} ${student.games == 1 ? 'game' : 'games'}';
    return AppCard(
      label: '${student.name}, ${levelNameForAdults(student.level)}. $here',
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: levelColor(student.level),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: Text(
              student.name.isEmpty ? '?' : student.name[0].toUpperCase(),
              style: AppText.head(24, height: 1),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.head(20),
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      levelNameForAdults(student.level),
                      style: AppText.fine(
                        15,
                        color: AppColors.ink,
                        w: FontWeight.w800,
                      ),
                    ),
                    Text(
                      here,
                      style: AppText.fine(
                        15,
                        color: away ? AppColors.orangeDeep : AppColors.inkSub,
                      ),
                    ),
                    if (played != null) Text(played, style: AppText.fine(15)),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 28),
        ],
      ),
    );
  }
}
