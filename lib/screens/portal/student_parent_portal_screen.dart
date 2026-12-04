import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_translations.dart';
import '../../data/local/curriculum_repository.dart';
import '../../data/models/homework_model.dart';
import '../../data/models/online_exam_model.dart';
import '../../data/models/student_model.dart';
import '../../providers/app_state_provider.dart';
import 'ebooks_library_screen.dart';
import 'exam_player_screen.dart';

class StudentParentPortalScreen extends StatefulWidget {
  final StudentModel? initialStudent;
  final bool embeddedInShell;

  const StudentParentPortalScreen({
    super.key,
    this.initialStudent,
    this.embeddedInShell = false,
  });

  @override
  State<StudentParentPortalScreen> createState() => _StudentParentPortalScreenState();
}

class _StudentParentPortalScreenState extends State<StudentParentPortalScreen> {
  int _currentTabIndex = 0;
  StudentModel? _selectedStudent;
  int _curriculumSelectedStd = 1;
  String _homeworkFilter = 'all'; // all, pending, completed

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AppStateProvider>();
      if (provider.currentStudent != null) {
        setState(() {
          _selectedStudent = provider.currentStudent;
          _curriculumSelectedStd = provider.currentStudent!.standard;
        });
      } else if (widget.initialStudent != null) {
        setState(() {
          _selectedStudent = widget.initialStudent;
          _curriculumSelectedStd = widget.initialStudent!.standard;
        });
      } else if (provider.students.isNotEmpty) {
        setState(() {
          _selectedStudent = provider.students.first;
          _curriculumSelectedStd = provider.students.first.standard;
        });
      }
    });
  }

  void _switchStudent(StudentModel student) {
    setState(() {
      _selectedStudent = student;
      _curriculumSelectedStd = student.standard;
    });
  }

  void _showStudentSwitcherBottomSheet(List<StudentModel> students) {
    final provider = context.read<AppStateProvider>();
    if ((provider.currentUser?.isStudent == true) ||
        provider.currentStudent != null) {
      return;
    }
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('portal_select_student'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView.separated(
                  itemCount: students.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, idx) {
                    final stu = students[idx];
                    final isSelected = stu.id == _selectedStudent?.id;

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      leading: CircleAvatar(
                        backgroundColor: isSelected ? const Color(0xFF1E88E5) : Colors.grey.shade200,
                        foregroundColor: isSelected ? Colors.white : Colors.black87,
                        child: Text(
                          '${stu.rollNoSem1}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        _displayStudentName(stu, context.appLanguage),
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? const Color(0xFF1E88E5) : Colors.black87,
                        ),
                      ),
                      subtitle: Text(
                        context.trParams('portal_student_meta', {
                          'std': '${stu.standard}',
                          'div': stu.division,
                          'roll': '${stu.rollNoSem1}',
                          'gr': stu.grNo,
                        }),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Color(0xFF1E88E5))
                          : null,
                      onTap: () {
                        _switchStudent(stu);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _displayStudentName(StudentModel student, String lang) {
    if (lang == AppTranslations.english && student.studentNameEn.trim().isNotEmpty) {
      return student.studentNameEn;
    }
    return student.studentNameMr.isNotEmpty ? student.studentNameMr : student.studentNameEn;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppStateProvider>();
    final lang = provider.currentLanguage;
    final isStudentUser =
        (provider.currentUser?.isStudent == true) || provider.currentStudent != null;
    final students = isStudentUser ? const <StudentModel>[] : provider.accessibleStudents;

    if (isStudentUser) {
      _selectedStudent = provider.currentStudent;
      if (_selectedStudent != null) {
        _curriculumSelectedStd = _selectedStudent!.standard;
      }
    } else if (widget.initialStudent != null && _selectedStudent == null) {
      _selectedStudent = widget.initialStudent;
      _curriculumSelectedStd = _selectedStudent!.standard;
    } else if (_selectedStudent == null && students.isNotEmpty) {
      _selectedStudent = students.first;
      _curriculumSelectedStd = _selectedStudent!.standard;
    }

    final student = _selectedStudent;

    // Check if school leaving certificate (L.C.) has been issued to this student
    if (student != null && provider.isStudentLeftSchool(student)) {
      return Scaffold(
        appBar: widget.embeddedInShell
            ? null
            : AppBar(
                title: Text(context.tr('portal_lc_closed')),
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    tooltip: context.tr('logout_short'),
                    onPressed: () => provider.logout(),
                  ),
                ],
              ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.school_outlined, size: 64, color: Color(0xFFDC2626)),
                ),
                const SizedBox(height: 20),
                Text(
                  context.tr('portal_lc_issued_title'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  context.trParams('portal_lc_issued_body', {
                    'name': _displayStudentName(student, lang),
                    'gr': student.grNo,
                    'lc': student.lcNo != null && student.lcNo!.isNotEmpty
                        ? ' (L.C. ${student.lcNo})'
                        : '',
                  }),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13.5, color: Color(0xFF475569), height: 1.5),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => provider.logout(),
                  icon: const Icon(Icons.logout, size: 18),
                  label: Text(context.tr('sidebar_logout_title')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final portalTabs = [
      (icon: Icons.home_rounded, label: context.tr('nav_home')),
      (icon: Icons.calendar_today_rounded, label: context.tr('nav_attendance')),
      (icon: Icons.assignment_rounded, label: context.tr('nav_homework')),
      (icon: Icons.quiz_rounded, label: context.tr('nav_exam')),
      (icon: Icons.menu_book_rounded, label: context.tr('nav_elearning')),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: widget.embeddedInShell
          ? null
          : AppBar(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              elevation: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.school.schoolName.isNotEmpty
                        ? provider.school.schoolName
                        : context.tr('default_school_name'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, color: Colors.white70),
                  ),
                  Text(
                    context.tr('portal_appbar_title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              actions: [
                // Switcher is strictly hidden for logged-in students; only available in staff preview
                if (students.isNotEmpty && !isStudentUser)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withOpacity(0.15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: () => _showStudentSwitcherBottomSheet(students),
                    icon: const Icon(Icons.swap_horiz, size: 18),
                    label: Text(context.tr('switch_student'), style: const TextStyle(fontSize: 12)),
                  ),
                if (provider.isLoggedIn && (provider.currentUser?.isStudent ?? false))
                  IconButton(
                    icon: const Icon(Icons.logout, size: 20),
                    tooltip: context.tr('logout'),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(ctx.tr('sidebar_logout_title')),
                          content: Text(ctx.tr('portal_logout_confirm')),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(ctx.tr('cancel_short')),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFDC2626),
                                foregroundColor: Colors.white,
                              ),
                              child: Text(ctx.tr('logout_short')),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true && mounted) {
                        await provider.logout();
                      }
                    },
                  ),
                const SizedBox(width: 8),
              ],
            ),
      body: student == null
          ? Center(child: Text(context.tr('portal_no_student_info')))
          : Column(
              children: [
                // Top Student Profile Header Card
                _buildStudentHeaderCard(student, students, isStudentUser),

                if (widget.embeddedInShell)
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(portalTabs.length, (i) {
                          final selected = _currentTabIndex == i;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              avatar: Icon(
                                portalTabs[i].icon,
                                size: 16,
                                color: selected ? Colors.white : const Color(0xFF1E88E5),
                              ),
                              label: Text(portalTabs[i].label),
                              selected: selected,
                              selectedColor: const Color(0xFF1E88E5),
                              backgroundColor: const Color(0xFFF1F5F9),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                                color: selected ? Colors.white : const Color(0xFF334155),
                              ),
                              onSelected: (_) => setState(() => _currentTabIndex = i),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),

                // Main Tab Body
                Expanded(
                  child: IndexedStack(
                    index: _currentTabIndex,
                    children: [
                      // Tab 0: Dashboard
                      _buildDashboardTab(student, provider),

                      // Tab 1: Attendance
                      _buildAttendanceTab(student, provider),

                      // Tab 2: Homework
                      _buildHomeworkTab(student, provider),

                      // Tab 3: Online Exams
                      _buildExamsTab(student, provider),

                      // Tab 4: E-Learning Syllabus
                      _buildCurriculumTab(student, provider),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: widget.embeddedInShell
          ? null
          : NavigationBar(
              selectedIndex: _currentTabIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _currentTabIndex = index;
                });
              },
              backgroundColor: Colors.white,
              elevation: 10,
              indicatorColor: const Color(0xFFE3F2FD),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home, color: Color(0xFF1E88E5)),
                  label: context.tr('nav_home'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.calendar_today_outlined),
                  selectedIcon: const Icon(Icons.calendar_today, color: Color(0xFF1E88E5)),
                  label: context.tr('nav_attendance'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.assignment_outlined),
                  selectedIcon: const Icon(Icons.assignment, color: Color(0xFF1E88E5)),
                  label: context.tr('nav_homework'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.quiz_outlined),
                  selectedIcon: const Icon(Icons.quiz, color: Color(0xFF1E88E5)),
                  label: context.tr('nav_exam'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book, color: Color(0xFF1E88E5)),
                  label: context.tr('nav_elearning'),
                ),
              ],
            ),
    );
  }

  // ----------------------------------------------------
  // Top Student Profile Header
  // ----------------------------------------------------
  Widget _buildStudentHeaderCard(StudentModel student, List<StudentModel> students, bool isStudentUser) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF1E88E5),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFFE3F2FD),
              foregroundColor: const Color(0xFF1E88E5),
              child: const Icon(Icons.person, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _displayStudentName(student, context.appLanguage),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Text(
                          context.trParams('portal_std_badge', {
                            'std': '${student.standard}',
                            'div': student.division,
                          }),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                      ),
                      Text(
                        context.trParams('portal_roll_label', {
                          'roll': '${student.rollNoSem1}',
                        }),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                      Text(
                        'GR: ${student.grNo}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!isStudentUser)
              IconButton(
                icon: const Icon(Icons.arrow_drop_down_circle_outlined, color: Color(0xFF1E88E5)),
                tooltip: context.tr('switch_student'),
                onPressed: () => _showStudentSwitcherBottomSheet(students),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock, size: 13, color: Color(0xFF059669)),
                    const SizedBox(width: 4),
                    Text(
                      context.tr('personal_account'),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF065F46)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // Tab 0: Dashboard (डॅशबोर्ड)
  // ----------------------------------------------------
  Widget _buildDashboardTab(StudentModel student, AppStateProvider provider) {
    final attSummary = provider.getStudentAttendanceSummary(student);
    final homeworkList = provider.getHomeworkForStudent(student);
    final pendingCount = homeworkList.where((h) => !h.isCompletedBy(student.id)).length;
    final exams = provider.getExamsForStandard(student.standard);
    final results = provider.getStudentExamResults(student.id);

    final double attPct = attSummary['percentage'] as double? ?? 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF1E88E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.trParams('portal_greeting', {
                          'name': _displayStudentName(student, provider.currentLanguage),
                        }),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr('portal_greeting_sub'),
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.school, color: Colors.white, size: 48),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Stat Cards Grid
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: context.tr('portal_att_pct'),
                  value: '${attPct.toStringAsFixed(1)}%',
                  icon: Icons.calendar_today,
                  color: attPct >= 75 ? Colors.green : Colors.orange,
                  subtitle: context.trParams('portal_days_ratio', {
                    'present': '${attSummary['totalAttendedDays']}',
                    'total': '${attSummary['totalWorkingDays']}',
                  }),
                  onTap: () => setState(() => _currentTabIndex = 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: context.tr('portal_pending_hw'),
                  value: context.trParams('portal_hw_count', {
                    'count': '$pendingCount',
                  }),
                  icon: Icons.assignment_outlined,
                  color: pendingCount == 0 ? Colors.green : Colors.red,
                  subtitle: pendingCount == 0
                      ? context.tr('portal_all_done')
                      : context.tr('portal_complete_soon'),
                  onTap: () => setState(() => _currentTabIndex = 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: context.tr('portal_exams_taken'),
                  value: '${results.length} / ${exams.length}',
                  icon: Icons.quiz_outlined,
                  color: const Color(0xFF6A1B9A),
                  subtitle: results.isNotEmpty
                      ? context.trParams('portal_last_grade', {
                          'grade': results.first.grade,
                        })
                      : context.tr('portal_test_pending'),
                  onTap: () => setState(() => _currentTabIndex = 3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: context.tr('portal_elearning_subjects'),
                  value: context.trParams('portal_subjects_count', {
                    'count': '${CurriculumRepository.getSubjectsForStandard(student.standard).length}',
                  }),
                  icon: Icons.menu_book,
                  color: const Color(0xFF00838F),
                  subtitle: context.tr('portal_balbharati_curriculum'),
                  onTap: () => setState(() => _currentTabIndex = 4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Pending Homework Preview Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  context.tr('portal_todays_hw'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _currentTabIndex = 2),
                child: Text(context.tr('portal_view_all')),
              ),
            ],
          ),
          if (homeworkList.isEmpty)
            _buildEmptyCard(context.tr('portal_no_hw'), Icons.check_circle_outline)
          else
            ...homeworkList.take(2).map((hw) => _buildHomeworkCard(hw, student, provider)),

          const SizedBox(height: 16),

          // Available Online Exams Preview Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  context.tr('portal_practice_exams'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _currentTabIndex = 3),
                child: Text(context.tr('portal_all_exams')),
              ),
            ],
          ),
          if (exams.isEmpty)
            _buildEmptyCard(context.tr('portal_no_exams'), Icons.assignment_turned_in)
          else
            ...exams.take(2).map((exam) => _buildExamCard(exam, student, provider)),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withOpacity(0.12),
                  foregroundColor: color,
                  child: Icon(icon, size: 20),
                ),
                const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // Tab 1: Attendance (उपस्थिती)
  // ----------------------------------------------------
  Widget _buildAttendanceTab(StudentModel student, AppStateProvider provider) {
    final summary = provider.getStudentAttendanceSummary(student);
    final double pct = summary['percentage'] as double? ?? 0.0;
    final totalAttended = summary['totalAttendedDays'] as int? ?? 0;
    final totalWorking = summary['totalWorkingDays'] as int? ?? 0;
    final monthly = summary['monthlyBreakdown'] as List<dynamic>? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circular Progress / Big Score Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: pct >= 75
                    ? [const Color(0xFF2E7D32), const Color(0xFF43A047)]
                    : [const Color(0xFFE65100), const Color(0xFFFB8C00)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (pct >= 75 ? Colors.green : Colors.orange).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  context.tr('portal_yearly_att'),
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  '${pct.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pct >= 75
                        ? context.tr('portal_excellent_att')
                        : context.tr('portal_low_att'),
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const Divider(color: Colors.white24, height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildAttStat(
                      context.tr('portal_working_days'),
                      context.trParams('portal_days_unit', {'days': '$totalWorking'}),
                    ),
                    Container(height: 30, width: 1, color: Colors.white24),
                    _buildAttStat(
                      context.tr('portal_present_days'),
                      context.trParams('portal_days_unit', {'days': '$totalAttended'}),
                    ),
                    Container(height: 30, width: 1, color: Colors.white24),
                    _buildAttStat(
                      context.tr('portal_absent_days'),
                      context.trParams('portal_days_unit', {
                        'days': '${totalWorking - totalAttended}',
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Monthly Attendance Table
          Text(
            context.tr('portal_monthly_att_title'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: monthly.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, idx) {
                final m = monthly[idx] as Map<String, dynamic>;
                final monthName = AppTranslations.translateMonth(
                  m['month']?.toString() ?? '',
                  context.appLanguage,
                );
                final present = m['present'] as int? ?? 0;
                final total = m['total'] as int? ?? 0;
                final monthPct = total > 0 ? (present / total) * 100 : 0.0;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${idx + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E88E5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              monthName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: total > 0 ? present / total : 0,
                                minHeight: 6,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  monthPct >= 75 ? Colors.green : Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$present / $total',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Text(
                            '${monthPct.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 11,
                              color: monthPct >= 75 ? Colors.green.shade800 : Colors.orange.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }

  // ----------------------------------------------------
  // Tab 2: Homework (घरचा अभ्यास / स्वाध्याय)
  // ----------------------------------------------------
  Widget _buildHomeworkTab(StudentModel student, AppStateProvider provider) {
    final allHw = provider.getHomeworkForStudent(student);

    List<HomeworkModel> filteredHw = allHw;
    if (_homeworkFilter == 'pending') {
      filteredHw = allHw.where((h) => !h.isCompletedBy(student.id)).toList();
    } else if (_homeworkFilter == 'completed') {
      filteredHw = allHw.where((h) => h.isCompletedBy(student.id)).toList();
    }

    return Column(
      children: [
        // Filter Bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Colors.white,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text(
                  context.tr('portal_filter_label'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: Text(
                    context.trParams('portal_filter_all', {
                      'count': '${allHw.length}',
                    }),
                  ),
                  selected: _homeworkFilter == 'all',
                  onSelected: (_) => setState(() => _homeworkFilter = 'all'),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: Text(
                    context.trParams('portal_filter_pending', {
                      'count': '${allHw.where((h) => !h.isCompletedBy(student.id)).length}',
                    }),
                  ),
                  selected: _homeworkFilter == 'pending',
                  onSelected: (_) => setState(() => _homeworkFilter = 'pending'),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: Text(
                    context.trParams('portal_filter_completed', {
                      'count': '${allHw.where((h) => h.isCompletedBy(student.id)).length}',
                    }),
                  ),
                  selected: _homeworkFilter == 'completed',
                  onSelected: (_) => setState(() => _homeworkFilter = 'completed'),
                ),
              ],
            ),
          ),
        ),

        // List
        Expanded(
          child: filteredHw.isEmpty
              ? _buildEmptyCard(
                  _homeworkFilter == 'pending'
                      ? context.tr('portal_no_pending_hw')
                      : context.tr('portal_no_class_hw'),
                  Icons.assignment_turned_in,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredHw.length,
                  itemBuilder: (context, idx) {
                    return _buildHomeworkCard(filteredHw[idx], student, provider);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHomeworkCard(HomeworkModel hw, StudentModel student, AppStateProvider provider) {
    final isDone = hw.isCompletedBy(student.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDone ? Colors.green.shade200 : Colors.grey.shade200,
          width: isDone ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    hw.subjectName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF1565C0),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  provider.toggleHomeworkStatus(hw.id, student.id);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDone ? Colors.green.shade50 : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDone ? Colors.green : Colors.orange,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: isDone ? Colors.green : Colors.orange,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isDone
                            ? context.tr('portal_done')
                            : context.tr('portal_pending'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDone ? Colors.green.shade900 : Colors.orange.shade900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hw.title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, height: 1.3),
          ),
          const SizedBox(height: 6),
          Text(
            hw.description,
            style: const TextStyle(fontSize: 13.5, color: Colors.black87, height: 1.4),
          ),
          const Divider(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.person_outline, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      hw.teacherName,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event, size: 16, color: hw.isOverdue && !isDone ? Colors.red : Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    context.trParams('portal_due_date', {
                      'date': '${hw.dueDate.day}/${hw.dueDate.month}/${hw.dueDate.year}',
                    }),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: hw.isOverdue && !isDone ? FontWeight.bold : FontWeight.normal,
                      color: hw.isOverdue && !isDone ? Colors.red : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // Tab 3: Online Exams (ऑनलाइन परीक्षा व सराव चाचण्या)
  // ----------------------------------------------------
  Widget _buildExamsTab(StudentModel student, AppStateProvider provider) {
    final exams = provider.getExamsForStandard(student.standard);
    final results = provider.getStudentExamResults(student.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6A1B9A), Color(0xFF8E24AA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.white, size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('portal_online_tests_banner'),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('portal_online_tests_desc'),
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Available Exams Section
          Text(
            context.tr('portal_active_tests'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (exams.isEmpty)
            _buildEmptyCard(context.tr('portal_no_exams'), Icons.assignment_outlined)
          else
            ...exams.map((exam) => _buildExamCard(exam, student, provider)),

          const SizedBox(height: 24),

          // Previous Results Section
          if (results.isNotEmpty) ...[
            Text(
              context.tr('portal_exam_history'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...results.map((res) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: res.isPassed ? Colors.green.shade50 : Colors.red.shade50,
                        shape: BoxShape.circle,
                        border: Border.all(color: res.isPassed ? Colors.green : Colors.red),
                      ),
                      child: Text(
                        res.grade,
                        style: TextStyle(
                          color: res.isPassed ? Colors.green.shade800 : Colors.red.shade800,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            res.examTitle,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            context.trParams('portal_date_label', {
                              'date': '${res.submittedAt.day}/${res.submittedAt.month}/${res.submittedAt.year}',
                            }),
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${res.score} / ${res.totalMarks}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: res.isPassed ? Colors.green.shade800 : Colors.red.shade800,
                          ),
                        ),
                        Text(
                          '${res.percentage.toStringAsFixed(1)}%',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildExamCard(OnlineExamModel exam, StudentModel student, AppStateProvider provider) {
    final existingResults = provider.getStudentExamResults(student.id).where((r) => r.examId == exam.id).toList();
    final hasTaken = existingResults.isNotEmpty;
    final latestResult = hasTaken ? existingResults.first : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    exam.subjectName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.purple.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (hasTaken && latestResult != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: latestResult.isPassed ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: latestResult.isPassed ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Text(
                    context.trParams('portal_marks_badge', {
                      'score': '${latestResult.score}',
                      'total': '${latestResult.totalMarks}',
                      'grade': latestResult.grade,
                    }),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: latestResult.isPassed ? Colors.green.shade900 : Colors.red.shade900,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            exam.title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            exam.description,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_outlined, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    context.trParams('portal_minutes', {
                      'min': '${exam.durationMinutes}',
                    }),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.format_list_numbered, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    context.trParams('portal_questions', {
                      'count': '${exam.questions.length}',
                    }),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.stars_outlined, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    context.trParams('portal_marks', {
                      'marks': '${exam.totalMarks}',
                    }),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: hasTaken ? Colors.grey.shade700 : const Color(0xFF1E88E5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExamPlayerScreen(
                      exam: exam,
                      student: student,
                    ),
                  ),
                );
              },
              icon: Icon(hasTaken ? Icons.replay : Icons.play_arrow, color: Colors.white, size: 18),
              label: Text(
                hasTaken
                    ? context.tr('portal_retake_test')
                    : context.tr('portal_start_test'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // Tab 4: E-Learning Curriculum (पुणे / बालभारती ई-पुस्तके व अभ्यासक्रम)
  // ----------------------------------------------------
  Widget _buildCurriculumTab(StudentModel student, AppStateProvider provider) {
    final isStudentUser =
        (provider.currentUser?.isStudent == true) || provider.currentStudent != null;
    final validStd = isStudentUser
        ? student.standard
        : (_curriculumSelectedStd > 0 ? _curriculumSelectedStd : student.standard).clamp(1, 7);
    return CurriculumEbooksBody(
      selectedStandard: validStd,
      lockToSelectedStandard: isStudentUser,
      onStandardChanged: (std) {
        if (isStudentUser) return;
        setState(() {
          _curriculumSelectedStd = std.clamp(1, 7);
        });
      },
      student: student,
    );
  }

  Widget _buildEmptyCard(String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}
