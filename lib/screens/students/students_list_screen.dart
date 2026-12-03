import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_translations.dart';
import '../../core/services/marathi_date_formatter.dart';
import '../../providers/app_state_provider.dart';
import '../../data/models/student_model.dart';
import '../reports/leaving_certificate_screen.dart';
import '../reports/general_register_extract_screen.dart';
import 'student_form_screen.dart';

class StudentsListScreen extends StatefulWidget {
  const StudentsListScreen({super.key});

  @override
  State<StudentsListScreen> createState() => _StudentsListScreenState();
}

class _StudentsListScreenState extends State<StudentsListScreen> {
  String _searchQuery = '';
  String _selectedGenderFilter = 'ALL';

  String _tr(String lang, String mr, String en, String hi) {
    if (lang == AppTranslations.english) return en;
    if (lang == AppTranslations.hindi) return hi;
    return mr;
  }

  String _classDisplay(int std, String lang) {
    if (lang == AppTranslations.marathi) {
      return MarathiDateFormatter.classToMarathi(std);
    }
    return AppTranslations.classChipLabel(std, lang);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final lang = state.currentLanguage;
    final currentUser = state.currentUser;
    final isStudent = currentUser?.isStudent ?? false;
    final isPeon = currentUser?.isPeon ?? false;
    final isMobile = MediaQuery.of(context).size.width < 720;

    if (isStudent || isPeon) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(context.tr('nav_students'), overflow: TextOverflow.ellipsis),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 52, color: Colors.redAccent),
                const SizedBox(height: 12),
                Text(
                  _tr(
                    lang,
                    'विद्यार्थी यादीमध्ये प्रवेश प्रतिबंधित आहे.',
                    'Access to the student directory is restricted for this role.',
                    'विद्यार्थी सूची अनुभाग इस भूमिका के लिए प्रतिबंधित है।',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final scopedYearStudents = state.getCurrentYearStudents(scoped: true);
    final canAddInSelectedClass = state.canEditStudentRecord(state.selectedStd, state.selectedDiv);

    final students = state.filteredStudents.where((s) {
      final sName = s.studentNameMr.toLowerCase();
      final sNameEn = s.studentNameEn.toLowerCase();
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          sName.contains(q) ||
          sNameEn.contains(q) ||
          s.grNo.toLowerCase().contains(q) ||
          s.getRollNo(state.selectedSemester).toString().contains(q);
      final matchesGender = _selectedGenderFilter == 'ALL' || s.gender == _selectedGenderFilter;
      return matchesSearch && matchesGender;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.trParams('students_list_header', {
            'std': _classDisplay(state.selectedStd, lang),
            'div': state.selectedDiv,
            'sem': '${state.selectedSemester}',
          }),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (canAddInSelectedClass)
            Padding(
              padding: EdgeInsets.only(right: isMobile ? 10 : 20),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const StudentFormScreen()),
                  );
                },
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: Text(isMobile ? context.tr('add_btn') : context.tr('new_admission_btn')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D6EFD),
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 18, vertical: 10),
                ),
              ),
            )
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 24),
        child: Column(
          children: [
            // Standard / Class Quick Switcher
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.filter_list, size: 20, color: Color(0xFF0D6EFD)),
                      const SizedBox(width: 8),
                      Text(
                        context.tr('select_class_filter'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: state.availableStandards.map((std) {
                        final isSelected = state.selectedStd == std;
                        final count = scopedYearStudents.where((s) => s.standard == std).length;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${_classDisplay(std, lang)} ($count)'),
                            selected: isSelected,
                            selectedColor: const Color(0xFF0D6EFD),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                            onSelected: (selected) {
                              if (selected) {
                                state.setStandard(std);
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: state.availableDivisions.contains(state.selectedDiv)
                            ? state.selectedDiv
                            : (state.availableDivisions.isNotEmpty ? state.availableDivisions.first : null),
                        items: state.availableDivisions.map((div) {
                          return DropdownMenuItem(
                            value: div,
                            child: Text(
                              context.trParams('division_label', {'div': div}),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) state.setDivision(val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Search & Gender Filter Toolbar
            Container(
              padding: EdgeInsets.all(isMobile ? 12 : 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stack = constraints.maxWidth < 680;
                  final searchField = TextField(
                    decoration: InputDecoration(
                      hintText: context.tr('search_students_hint'),
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                  );
                  final genderSeg = SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'ALL', label: Text(context.tr('gender_all'))),
                        ButtonSegment(value: 'M', label: Text(context.tr('gender_boys'))),
                        ButtonSegment(value: 'F', label: Text(context.tr('gender_girls'))),
                      ],
                      selected: {_selectedGenderFilter},
                      onSelectionChanged: (set) {
                        setState(() {
                          _selectedGenderFilter = set.first;
                        });
                      },
                    ),
                  );

                  if (stack) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        searchField,
                        const SizedBox(height: 10),
                        Align(alignment: Alignment.centerLeft, child: genderSeg),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: searchField),
                      const SizedBox(width: 16),
                      genderSeg,
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Students Data Table
            Expanded(
              child: Card(
                child: students.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.people_outline, size: 56, color: AppColors.textMuted),
                              const SizedBox(height: 12),
                              Text(
                                context.trParams('no_students_in_class', {
                                  'std': _classDisplay(state.selectedStd, lang),
                                  'div': state.selectedDiv,
                                }),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                              ),
                              if (canAddInSelectedClass) ...[
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const StudentFormScreen()),
                                    );
                                  },
                                  icon: const Icon(Icons.add),
                                  label: Text(context.tr('add_admission_btn')),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0D6EFD),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                              dataRowMinHeight: 52,
                              dataRowMaxHeight: 60,
                              columns: [
                                DataColumn(label: Text(context.tr('col_roll_no'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text(context.tr('col_gr_no'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text(context.tr('col_student_name'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text(context.tr('col_father_name'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text(context.tr('col_mother_name'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text(context.tr('col_class_div'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text(context.tr('col_gender'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text(context.tr('col_caste_cat'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text(context.tr('col_dob'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text(context.tr('col_actions'), style: const TextStyle(fontWeight: FontWeight.bold))),
                              ],
                              rows: students.map((stu) {
                                final rollNo = stu.getRollNo(state.selectedSemester);
                                final dobFormatted = DateFormat('dd/MM/yyyy').format(stu.dateOfBirth);
                                final casteVal = stu.caste.trim();
                                final catVal = stu.casteCategory.trim();
                                final casteDisplay = casteVal.isNotEmpty
                                    ? (catVal.isNotEmpty ? '$casteVal ($catVal)' : casteVal)
                                    : (catVal.isNotEmpty ? catVal : '-');
                                final stuName = lang == AppTranslations.english && stu.studentNameEn.trim().isNotEmpty
                                    ? stu.studentNameEn
                                    : stu.studentNameMr;
                                final rowCanEdit = state.canEditStudentRecord(stu.standard, stu.division);

                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          '$rollNo',
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                        ),
                                      ),
                                    ),
                                    DataCell(Text(stu.grNo, style: const TextStyle(fontWeight: FontWeight.bold))),
                                    DataCell(
                                      Text(
                                        stuName,
                                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                      ),
                                    ),
                                    DataCell(Text(stu.fatherName)),
                                    DataCell(Text(stu.motherName)),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEFF6FF),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: const Color(0xFFBFDBFE)),
                                        ),
                                        child: Text(
                                          '${_classDisplay(stu.standard, lang)} (${stu.division})',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1D4ED8),
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: stu.gender == 'F' ? const Color(0xFFFCE7F3) : const Color(0xFFE0F2FE),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          stu.gender == 'F'
                                              ? context.tr('gender_female')
                                              : context.tr('gender_male'),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: stu.gender == 'F' ? const Color(0xFFDB2777) : const Color(0xFF0284C7),
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Chip(
                                        label: Text(
                                          casteDisplay,
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                        padding: EdgeInsets.zero,
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ),
                                    DataCell(Text(dobFormatted)),
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.description_outlined, size: 18, color: Color(0xFFD32F2F)),
                                            tooltip: context.tr('tooltip_lc'),
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(builder: (_) => LeavingCertificateScreen(initialStudent: stu)),
                                              );
                                            },
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.menu_book_outlined, size: 18, color: Color(0xFFB45309)),
                                            tooltip: context.tr('tooltip_gr'),
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(builder: (_) => GeneralRegisterExtractScreen(initialStudent: stu)),
                                              );
                                            },
                                          ),
                                          if (rowCanEdit) ...[
                                            IconButton(
                                              icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF0D6EFD)),
                                              tooltip: context.tr('tooltip_edit'),
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(builder: (_) => StudentFormScreen(studentToEdit: stu)),
                                                );
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.gradeD),
                                              tooltip: context.tr('delete'),
                                              onPressed: () {
                                                _confirmDelete(context, stu, rollNo, lang);
                                              },
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, StudentModel student, int rollNo, String lang) {
    final name = lang == AppTranslations.english && student.studentNameEn.trim().isNotEmpty
        ? student.studentNameEn
        : student.studentNameMr;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_tr(lang, 'विद्यार्थी हटवा?', 'Delete Student?', 'विद्यार्थी हटाएँ?')),
        content: Text(
          _tr(
            lang,
            '$name (हजेरी क्र. $rollNo) या विद्यार्थ्याची सर्व माहिती हटवायची आहे का?',
            'Are you sure you want to delete all records of $name (Roll No. $rollNo)?',
            'क्या आप $name (रोल नं. $rollNo) के सभी रिकॉर्ड हटाना चाहते हैं?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_tr(lang, 'रद्द करा', 'Cancel', 'रद्द करें')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.gradeD),
            onPressed: () {
              context.read<AppStateProvider>().deleteStudent(student.id);
              Navigator.pop(ctx);
            },
            child: Text(_tr(lang, 'हटवा', 'Delete', 'हटाएँ')),
          ),
        ],
      ),
    );
  }
}
