import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_translations.dart';
import '../../data/models/descriptive_note_model.dart';
import '../../data/models/student_model.dart';
import '../../providers/app_state_provider.dart';

class DescriptiveNotesScreen extends StatefulWidget {
  const DescriptiveNotesScreen({super.key});

  @override
  State<DescriptiveNotesScreen> createState() => _DescriptiveNotesScreenState();
}

class _DescriptiveNotesScreenState extends State<DescriptiveNotesScreen> {
  String? _selectedStudentId;

  String _tr(String lang, String mr, String en, String hi) {
    if (lang == AppTranslations.english) return en;
    if (lang == AppTranslations.hindi) return hi;
    return mr;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final lang = state.currentLanguage;
    final currentUser = state.currentUser;
    final isStudent = currentUser?.isStudent ?? false;
    final isPeon = currentUser?.isPeon ?? false;
    final isMobile = MediaQuery.of(context).size.width < 760;

    if (isStudent || isPeon) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(context.tr('nav_desc_notes'), overflow: TextOverflow.ellipsis),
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
                    'वर्णनात्मक नोंदी विभागात प्रवेश प्रतिबंधित आहे.',
                    'Access to descriptive notes is restricted for this role.',
                    'वर्णनात्मक टिप्पणियाँ अनुभाग इस भूमिका के लिए प्रतिबंधित है।',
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

    final students = state.filteredStudents;
    final StudentModel? currentStudent = students.isEmpty
        ? null
        : students.firstWhere(
            (s) => s.id == _selectedStudentId,
            orElse: () => students.first,
          );
    if (currentStudent != null && _selectedStudentId != currentStudent.id) {
      _selectedStudentId = currentStudent.id;
    }

    final note = currentStudent != null
        ? (state.findDescriptiveNote(currentStudent.id, state.selectedSemester) ??
            DescriptiveNoteModel(
              id: 'note_${currentStudent.id}_${state.selectedSemester}',
              schoolId: state.school.id,
              academicYearId: state.currentYear.id,
              studentId: currentStudent.id,
              standard: currentStudent.standard,
              division: currentStudent.division,
              semester: state.selectedSemester,
            ))
        : null;

    final canEdit = currentStudent != null &&
        state.canEditStudentRecord(currentStudent.standard, currentStudent.division);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.trParams('desc_notes_header', {
            'std': '${state.selectedStd}',
            'div': state.selectedDiv,
            'sem': '${state.selectedSemester}',
          }),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (canEdit && note != null)
            Padding(
              padding: EdgeInsets.only(right: isMobile ? 10 : 20),
              child: ElevatedButton.icon(
                onPressed: () {
                  state.updateDescriptiveNote(note);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.trRead('notes_saved_toast')),
                      backgroundColor: AppColors.gradeA1,
                    ),
                  );
                },
                icon: const Icon(Icons.save, size: 18),
                label: Text(isMobile ? context.tr('save_btn') : context.tr('save_notes_btn')),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            )
        ],
      ),
      body: students.isEmpty || currentStudent == null || note == null
          ? Center(child: Text(context.tr('no_students_short')))
          : LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 760;
                final editorPane = _buildEditorPane(
                  context,
                  state,
                  currentStudent,
                  note,
                  lang,
                  canEdit,
                  narrow,
                );

                if (narrow) {
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        color: Colors.white,
                        child: DropdownButtonFormField<String>(
                          value: currentStudent.id,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: context.trParams('select_student_count', {
                              'count': '${students.length}',
                            }),
                            isDense: true,
                            border: const OutlineInputBorder(),
                          ),
                          items: students.map((stu) {
                            final name = lang == AppTranslations.english && stu.studentNameEn.trim().isNotEmpty
                                ? stu.studentNameEn
                                : stu.studentNameMr;
                            return DropdownMenuItem(
                              value: stu.id,
                              child: Text(
                                '${stu.getRollNo(state.selectedSemester)}. $name (GR: ${stu.grNo})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedStudentId = val);
                            }
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(child: editorPane),
                    ],
                  );
                }

                return Row(
                  children: [
                    Container(
                      width: 290,
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            color: const Color(0xFFF1F5F9),
                            child: Row(
                              children: [
                                const Icon(Icons.people, size: 20, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    context.trParams('select_student_count', {
                                      'count': '${students.length}',
                                    }),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView.separated(
                              itemCount: students.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, idx) {
                                final stu = students[idx];
                                final isSelected = stu.id == currentStudent.id;
                                final rollNo = stu.getRollNo(state.selectedSemester);
                                final name = lang == AppTranslations.english && stu.studentNameEn.trim().isNotEmpty
                                    ? stu.studentNameEn
                                    : stu.studentNameMr;

                                return ListTile(
                                  selected: isSelected,
                                  selectedTileColor: AppColors.primary.withOpacity(0.08),
                                  leading: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: isSelected ? AppColors.primary : const Color(0xFFE2E8F0),
                                    child: Text(
                                      '$rollNo',
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : AppColors.textPrimary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  subtitle: Text('GR: ${stu.grNo} • ${stu.genderTextMr}', style: const TextStyle(fontSize: 11)),
                                  trailing: const Icon(Icons.chevron_right, size: 16, color: AppColors.textMuted),
                                  onTap: () {
                                    setState(() {
                                      _selectedStudentId = stu.id;
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: editorPane),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildEditorPane(
    BuildContext context,
    AppStateProvider state,
    StudentModel currentStudent,
    DescriptiveNoteModel note,
    String lang,
    bool canEdit,
    bool isMobile,
  ) {
    final displayName = lang == AppTranslations.english && currentStudent.studentNameEn.trim().isNotEmpty
        ? currentStudent.studentNameEn
        : currentStudent.studentNameMr;
    final subjects = state.currentStdSubjects;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$displayName (${_tr(lang, 'हजेरी क्र.', 'Roll No.', 'रोल नं.')} ${currentStudent.getRollNo(state.selectedSemester)})',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            _tr(
                              lang,
                              'इयत्ता ${state.selectedStd} • तुकडी ${state.selectedDiv} • सत्र ${state.selectedSemester}',
                              'Std ${state.selectedStd} • Div ${state.selectedDiv} • Sem ${state.selectedSemester}',
                              'कक्षा ${state.selectedStd} • टुकड़ी ${state.selectedDiv} • सत्र ${state.selectedSemester}',
                            ),
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (canEdit)
                  ElevatedButton.icon(
                    onPressed: () => _copyDefaultNotes(state, note, currentStudent),
                    icon: const Icon(Icons.auto_awesome, size: 16),
                    label: Text(
                      _tr(lang, 'नमुन्यावरून भरा (Auto Fill)', 'Auto Fill Sample Notes', 'नमूना भरें'),
                    ),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentDark),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text(
            _tr(
              lang,
              'सर्वकष निरीक्षणे (General Observations)',
              'General Observations',
              'सामान्य अवलोकन',
            ),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          _buildRemarkRow(
            studentId: currentStudent.id,
            semester: state.selectedSemester,
            lang: lang,
            canEdit: canEdit,
            title: _tr(lang, 'विशेष प्रगती (s10 - Special Progress)', 'Special Progress (s10)', 'विशेष प्रगति (s10)'),
            code: 's10',
            text: note.s10,
            onChanged: (val) {
              note.s10 = val;
              state.updateDescriptiveNote(note);
            },
          ),
          _buildRemarkRow(
            studentId: currentStudent.id,
            semester: state.selectedSemester,
            lang: lang,
            canEdit: canEdit,
            title: _tr(lang, 'आवड / छंद (s11 - Interests & Hobbies)', 'Interests & Hobbies (s11)', 'रुचि / शौक (s11)'),
            code: 's11',
            text: note.s11,
            onChanged: (val) {
              note.s11 = val;
              state.updateDescriptiveNote(note);
            },
          ),
          _buildRemarkRow(
            studentId: currentStudent.id,
            semester: state.selectedSemester,
            lang: lang,
            canEdit: canEdit,
            title: _tr(lang, 'सुधारणा आवश्यक (s12 - Scope for Improvement)', 'Scope for Improvement (s12)', 'सुधार आवश्यक (s12)'),
            code: 's12',
            text: note.s12,
            onChanged: (val) {
              note.s12 = val;
              state.updateDescriptiveNote(note);
            },
          ),
          _buildRemarkRow(
            studentId: currentStudent.id,
            semester: state.selectedSemester,
            lang: lang,
            canEdit: canEdit,
            title: _tr(lang, 'व्यक्तिमत्त्व गुणविशेष (s13 - Personality & Habits)', 'Personality & Habits (s13)', 'व्यक्तित्व विशेषताएँ (s13)'),
            code: 's13',
            text: note.s13,
            onChanged: (val) {
              note.s13 = val;
              state.updateDescriptiveNote(note);
            },
          ),
          const SizedBox(height: 20),

          Text(
            _tr(
              lang,
              'विषयनिहाय वर्णनात्मक नोंदी (Subject-wise Observations)',
              'Subject-wise Observations',
              'विषयवार वर्णनात्मक टिप्पणियाँ',
            ),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          ...subjects.map((sub) {
            final subTitle = lang == AppTranslations.english && sub.subjectNameEn.trim().isNotEmpty
                ? '${sub.subjectNameEn} (${sub.subjectCode})'
                : '${sub.subjectNameMr} (${sub.subjectCode})';
            return _buildRemarkRow(
              studentId: currentStudent.id,
              semester: state.selectedSemester,
              lang: lang,
              canEdit: canEdit,
              title: subTitle,
              code: sub.subjectCode,
              text: note.getRemark(sub.subjectCode),
              onChanged: (val) {
                note.setRemark(sub.subjectCode, val);
                state.updateDescriptiveNote(note);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRemarkRow({
    required String studentId,
    required int semester,
    required String lang,
    required bool canEdit,
    required String title,
    required String code,
    required String text,
    required ValueChanged<String> onChanged,
  }) {
    final state = context.read<AppStateProvider>();
    final bankList = state.remarksBank[code] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
              if (canEdit && bankList.isNotEmpty)
                TextButton.icon(
                  onPressed: () => _openRemarksPickerModal(title, lang, bankList, onChanged),
                  icon: const Icon(Icons.list_alt, size: 16, color: AppColors.primary),
                  label: Text(
                    _tr(lang, 'भांडारातून निवडा (Pick from Bank)', 'Pick from Bank', 'बैंक से चुनें'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _RemarkTextField(
            key: ValueKey('remark_${studentId}_${semester}_$code'),
            text: text,
            readOnly: !canEdit,
            hintText: _tr(
              lang,
              'नोंद येथे टाइप करा किंवा वरील बटणावर क्लिक करून निवडा...',
              'Type remark here or pick from the bank above...',
              'यहाँ टिप्पणी लिखें या ऊपर दिए बैंक से चुनें...',
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  void _openRemarksPickerModal(
    String title,
    String lang,
    List<String> bank,
    ValueChanged<String> onSelect,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _tr(lang, '$title - पूर्वनिर्धारित नोंदी निवडा', '$title - Pick Predefined Remark', '$title - पूर्वनिर्धारित टिप्पणी चुनें'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 520,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: bank.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, idx) {
              final remark = bank[idx];
              return ListTile(
                dense: true,
                title: Text(remark, style: const TextStyle(fontSize: 13)),
                trailing: const Icon(Icons.add_circle_outline, color: AppColors.teal, size: 18),
                onTap: () {
                  onSelect(remark);
                  Navigator.pop(ctx);
                  setState(() {});
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_tr(lang, 'बंद करा', 'Close', 'बंद करें')),
          ),
        ],
      ),
    );
  }

  void _copyDefaultNotes(
    AppStateProvider state,
    DescriptiveNoteModel note,
    StudentModel student,
  ) {
    final isGirl = student.gender == 'F';
    setState(() {
      note.s10 = isGirl
          ? 'शालेय शिस्त आत्मसात करते. दररोज शाळेत उपस्थित राहते. चित्रकलेत विशेष प्रगती.'
          : 'शालेय शिस्त आत्मसात करतो. दररोज शाळेत उपस्थित राहतो. चित्रकलेत विशेष प्रगती.';
      note.s11 = 'चित्रे काढणे, वाचन करणे व खेळात सहभागी होणे.';
      note.s12 = 'इंग्रजी शब्दसंपत्ती वाढवावी. वाचन व लेखनाकडे सातत्याने लक्ष द्यावे.';
      note.s13 = isGirl
          ? 'नेहमी हसतमुख असते. वैयक्तिक स्वच्छतेकडे लक्ष देते. शिक्षकाविषयी आदर बाळगते.'
          : 'नेहमी हसतमुख असतो. वैयक्तिक स्वच्छतेकडे लक्ष देतो. शिक्षकाविषयी आदर बाळगतो.';
      note.s1 = isGirl ? 'कविता तालासुरात साभिनय म्हणते.' : 'कविता तालासुरात साभिनय म्हणतो.';
      note.s2 = isGirl ? 'हिंदी शब्दों का शुद्ध उच्चारण करती है।' : 'हिंदी शब्दों का शुद्ध उच्चारण करता है।';
      note.s3 = 'Copies the letters and words correctly and reads simple sentences.';
      note.s4 = isGirl ? 'संख्या वाचन व प्राथमिक क्रिया अचूक करते.' : 'संख्या वाचन व प्राथमिक क्रिया अचूक करतो.';
      note.s5 = isGirl ? 'परिसरातील घटकांचे निरीक्षण करून नोंद घेते.' : 'परिसरातील घटकांचे निरीक्षण करून नोंद घेतो.';
      note.s6 = isGirl ? 'ऐतिहासिक घटना व भौगोलिक माहिती समजून घेते.' : 'ऐतिहासिक घटना व भौगोलिक माहिती समजून घेतो.';
      note.s7 = isGirl ? 'चित्रे सुंदर काढते व रंग भरते.' : 'चित्रे सुंदर काढतो व रंग भरतो.';
      note.s8 = isGirl ? 'स्वनिर्मित कागदी वस्तू तयार करते.' : 'स्वनिर्मित कागदी वस्तू तयार करतो.';
      note.s9 = isGirl ? 'खेळात उत्स्फूर्तपणे भाग घेते.' : 'खेळात उत्स्फूर्तपणे भाग घेतो.';
      state.updateDescriptiveNote(note);
    });
  }
}

class _RemarkTextField extends StatefulWidget {
  final String text;
  final bool readOnly;
  final String hintText;
  final ValueChanged<String> onChanged;

  const _RemarkTextField({
    super.key,
    required this.text,
    required this.readOnly,
    required this.hintText,
    required this.onChanged,
  });

  @override
  State<_RemarkTextField> createState() => _RemarkTextFieldState();
}

class _RemarkTextFieldState extends State<_RemarkTextField> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
  }

  @override
  void didUpdateWidget(covariant _RemarkTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text && !_focusNode.hasFocus) {
      _controller.text = widget.text;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      readOnly: widget.readOnly,
      maxLines: 2,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        fillColor: const Color(0xFFF8FAFC),
        filled: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onChanged: widget.onChanged,
    );
  }
}
