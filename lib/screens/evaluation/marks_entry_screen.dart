import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_translations.dart';
import '../../data/models/evaluation_model.dart';
import '../../data/models/subject_model.dart';
import '../../providers/app_state_provider.dart';

class MarksEntryScreen extends StatefulWidget {
  const MarksEntryScreen({super.key});

  @override
  State<MarksEntryScreen> createState() => _MarksEntryScreenState();
}

class _MarksEntryScreenState extends State<MarksEntryScreen> {
  String _tr(String lang, String mr, String en, String hi) {
    if (lang == AppTranslations.english) return en;
    if (lang == AppTranslations.hindi) return hi;
    return mr;
  }

  ({int fe2, int fe4, int fe6, int fe7, int se1, int se3}) _subjectMaxes(
    SubjectModel subject,
  ) {
    final fMax = subject.formativeMax > 0 ? subject.formativeMax : 70;
    final sMax = subject.summativeMax > 0 ? subject.summativeMax : 30;

    int fe2, fe4, fe6, fe7;
    if (fMax == 70) {
      fe2 = 20;
      fe4 = 15;
      fe6 = 20;
      fe7 = 15;
    } else if (fMax == 60) {
      fe2 = 20;
      fe4 = 10;
      fe6 = 20;
      fe7 = 10;
    } else {
      fe2 = (fMax * 0.30).round();
      fe4 = (fMax * 0.20).round();
      fe6 = (fMax * 0.30).round();
      fe7 = (fMax - fe2 - fe4 - fe6).clamp(0, fMax);
    }

    int se1, se3;
    if (sMax == 30) {
      se1 = 10;
      se3 = 20;
    } else if (sMax == 40) {
      se1 = 15;
      se3 = 25;
    } else {
      se1 = (sMax / 3).round();
      se3 = (sMax - se1).clamp(0, sMax);
    }

    return (fe2: fe2, fe4: fe4, fe6: fe6, fe7: fe7, se1: se1, se3: se3);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final lang = state.currentLanguage;
    final currentUser = state.currentUser;
    final isStudent = currentUser?.isStudent ?? false;
    final isPeon = currentUser?.isPeon ?? false;
    final isMobile = MediaQuery.of(context).size.width < 700;

    if (isStudent || isPeon) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(context.tr('nav_marks_entry'), overflow: TextOverflow.ellipsis),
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
                    'गुणनोंदणी विभागात प्रवेश प्रतिबंधित आहे.',
                    'Access to marks entry is restricted for this role.',
                    'अंक प्रविष्टि अनुभाग इस भूमिका के लिए प्रतिबंधित है।',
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
    final stdSubjects = state.currentStdSubjects;
    final currentSubject = stdSubjects.isEmpty
        ? state.selectedSubject
        : stdSubjects.firstWhere(
            (s) => s.subjectCode == state.selectedSubject.subjectCode,
            orElse: () => stdSubjects.first,
          );
    final canEdit = state.canEditStudentRecord(state.selectedStd, state.selectedDiv);
    final maxes = _subjectMaxes(currentSubject);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.trParams('marks_entry_header', {
            'std': '${state.selectedStd}',
            'div': state.selectedDiv,
            'sem': '${state.selectedSemester}',
          }),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (canEdit)
            Padding(
              padding: EdgeInsets.only(right: isMobile ? 10 : 20),
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.trRead('marks_saved_toast')),
                      backgroundColor: AppColors.gradeA1,
                    ),
                  );
                },
                icon: const Icon(Icons.save, size: 18),
                label: Text(isMobile ? context.tr('save_btn') : context.tr('save_marks_btn')),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            )
        ],
      ),
      body: stdSubjects.isEmpty
          ? Center(
              child: Text(
                _tr(
                  lang,
                  'या इयत्तेसाठी विषय उपलब्ध नाहीत.',
                  'No subjects configured for this standard.',
                  'इस कक्षा के लिए कोई विषय उपलब्ध नहीं है।',
                ),
              ),
            )
          : Column(
              children: [
                // Subject Selection Bar
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24, vertical: 10),
                  color: Colors.white,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: stdSubjects.map((sub) {
                        final isSelected = sub.subjectCode == currentSubject.subjectCode;
                        final subLabel = lang == AppTranslations.english && sub.subjectNameEn.trim().isNotEmpty
                            ? sub.subjectNameEn
                            : sub.shortName;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              '$subLabel (${sub.formativeMax}+${sub.summativeMax})',
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            backgroundColor: const Color(0xFFF1F5F9),
                            onSelected: (selected) {
                              if (selected) state.setSubject(sub);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const Divider(height: 1),

                // Marks Matrix Table
                Expanded(
                  child: students.isEmpty
                      ? Center(child: Text(context.tr('no_students_add_first')))
                      : Padding(
                          padding: EdgeInsets.all(isMobile ? 12 : 24),
                          child: Card(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: DataTable(
                                    headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                                    columnSpacing: 16,
                                    dataRowMinHeight: 52,
                                    dataRowMaxHeight: 56,
                                    columns: [
                                      DataColumn(label: Text(context.tr('col_roll_no'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(label: Text(context.tr('col_student_short_name'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(
                                        label: Tooltip(
                                          message: 'FE2 (Max ${maxes.fe2})',
                                          child: Text('${context.tr('col_fe2')} (${maxes.fe2})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Tooltip(
                                          message: 'FE4 (Max ${maxes.fe4})',
                                          child: Text('${context.tr('col_fe4')} (${maxes.fe4})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Tooltip(
                                          message: 'FE6 (Max ${maxes.fe6})',
                                          child: Text('${context.tr('col_fe6')} (${maxes.fe6})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Tooltip(
                                          message: 'FE7 (Max ${maxes.fe7})',
                                          child: Text('${context.tr('col_fe7')} (${maxes.fe7})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(color: AppColors.teal.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
                                          child: Text(
                                            context.trParams('col_fet', {'max': '${currentSubject.formativeMax}'}),
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.teal, fontSize: 11),
                                          ),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Tooltip(
                                          message: 'SE1 (Max ${maxes.se1})',
                                          child: Text('${context.tr('col_se1')} (${maxes.se1})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Tooltip(
                                          message: 'SE3 (Max ${maxes.se3})',
                                          child: Text('${context.tr('col_se3')} (${maxes.se3})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                        ),
                                      ),
                                      DataColumn(
                                        label: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
                                          child: Text(
                                            context.trParams('col_set', {'max': '${currentSubject.summativeMax}'}),
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 11),
                                          ),
                                        ),
                                      ),
                                      DataColumn(label: Text(context.tr('col_tet'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                      DataColumn(label: Text(context.tr('col_pct'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                      DataColumn(label: Text(context.tr('col_grade'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                    ],
                                    rows: students.map((stu) {
                                      final eval = state.findEvaluation(stu.id, state.selectedSemester, currentSubject.subjectCode) ??
                                          EvaluationModel(
                                            id: 'eval_${stu.id}_sem${state.selectedSemester}_${currentSubject.subjectCode}',
                                            schoolId: state.school.id,
                                            academicYearId: state.currentYear.id,
                                            studentId: stu.id,
                                            standard: stu.standard,
                                            division: stu.division,
                                            semester: state.selectedSemester,
                                            subjectCode: currentSubject.subjectCode,
                                          );
                                      final rollNo = stu.getRollNo(state.selectedSemester);
                                      final rowCanEdit = canEdit && state.canEditStudentRecord(stu.standard, stu.division);
                                      final displayName = lang == AppTranslations.english && stu.studentNameEn.trim().isNotEmpty
                                          ? stu.studentNameEn
                                          : stu.studentNameMr;
                                      final keyPrefix = 'marks_${state.currentYear.id}_${state.selectedSemester}_${currentSubject.subjectCode}_${stu.id}';

                                      return DataRow(
                                        cells: [
                                          DataCell(Center(child: Text('$rollNo', style: const TextStyle(fontWeight: FontWeight.bold)))),
                                          DataCell(
                                            SizedBox(
                                              width: 170,
                                              child: Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                                            ),
                                          ),
                                          DataCell(_buildMarksCell(
                                            cellKey: '${keyPrefix}_fe2',
                                            value: eval.fe2,
                                            max: maxes.fe2.toDouble(),
                                            canEdit: rowCanEdit,
                                            onChanged: (val) {
                                              eval.fe2 = val;
                                              eval.recalculate(currentSubject.formativeMax, currentSubject.summativeMax);
                                              state.updateEvaluation(eval);
                                            },
                                          )),
                                          DataCell(_buildMarksCell(
                                            cellKey: '${keyPrefix}_fe4',
                                            value: eval.fe4,
                                            max: maxes.fe4.toDouble(),
                                            canEdit: rowCanEdit,
                                            onChanged: (val) {
                                              eval.fe4 = val;
                                              eval.recalculate(currentSubject.formativeMax, currentSubject.summativeMax);
                                              state.updateEvaluation(eval);
                                            },
                                          )),
                                          DataCell(_buildMarksCell(
                                            cellKey: '${keyPrefix}_fe6',
                                            value: eval.fe6,
                                            max: maxes.fe6.toDouble(),
                                            canEdit: rowCanEdit,
                                            onChanged: (val) {
                                              eval.fe6 = val;
                                              eval.recalculate(currentSubject.formativeMax, currentSubject.summativeMax);
                                              state.updateEvaluation(eval);
                                            },
                                          )),
                                          DataCell(_buildMarksCell(
                                            cellKey: '${keyPrefix}_fe7',
                                            value: eval.fe7,
                                            max: maxes.fe7.toDouble(),
                                            canEdit: rowCanEdit,
                                            onChanged: (val) {
                                              eval.fe7 = val;
                                              eval.recalculate(currentSubject.formativeMax, currentSubject.summativeMax);
                                              state.updateEvaluation(eval);
                                            },
                                          )),
                                          DataCell(
                                            Center(
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(color: AppColors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                                child: Text(
                                                  eval.fet.toStringAsFixed(0),
                                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.teal),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataCell(_buildMarksCell(
                                            cellKey: '${keyPrefix}_se1',
                                            value: eval.se1,
                                            max: maxes.se1.toDouble(),
                                            canEdit: rowCanEdit,
                                            onChanged: (val) {
                                              eval.se1 = val;
                                              eval.recalculate(currentSubject.formativeMax, currentSubject.summativeMax);
                                              state.updateEvaluation(eval);
                                            },
                                          )),
                                          DataCell(_buildMarksCell(
                                            cellKey: '${keyPrefix}_se3',
                                            value: eval.se3,
                                            max: maxes.se3.toDouble(),
                                            canEdit: rowCanEdit,
                                            onChanged: (val) {
                                              eval.se3 = val;
                                              eval.recalculate(currentSubject.formativeMax, currentSubject.summativeMax);
                                              state.updateEvaluation(eval);
                                            },
                                          )),
                                          DataCell(
                                            Center(
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                                child: Text(
                                                  eval.set.toStringAsFixed(0),
                                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            Center(
                                              child: Text(
                                                eval.tet.toStringAsFixed(0),
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            Center(
                                              child: Text(
                                                '${eval.percentage.toStringAsFixed(0)}%',
                                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            Center(
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: AppColors.getGradeColor(eval.grade).withOpacity(0.15),
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: AppColors.getGradeColor(eval.grade).withOpacity(0.5)),
                                                ),
                                                child: Text(
                                                  eval.grade,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.getGradeColor(eval.grade),
                                                  ),
                                                ),
                                              ),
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
                ),
              ],
            ),
    );
  }

  Widget _buildMarksCell({
    required String cellKey,
    required double value,
    required double max,
    required bool canEdit,
    required ValueChanged<double> onChanged,
  }) {
    if (!canEdit) {
      return Center(
        child: Text(
          value > 0 ? value.toStringAsFixed(0) : '0',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      );
    }

    return _MarksNumberField(
      key: ValueKey(cellKey),
      value: value,
      max: max,
      onChanged: onChanged,
    );
  }
}

class _MarksNumberField extends StatefulWidget {
  final double value;
  final double max;
  final ValueChanged<double> onChanged;

  const _MarksNumberField({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  State<_MarksNumberField> createState() => _MarksNumberFieldState();
}

class _MarksNumberFieldState extends State<_MarksNumberField> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.value > 0 ? widget.value.toStringAsFixed(0) : '',
    );
  }

  @override
  void didUpdateWidget(covariant _MarksNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus && oldWidget.value != widget.value) {
      _controller.text = widget.value > 0 ? widget.value.toStringAsFixed(0) : '';
      _hasError = false;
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
    return SizedBox(
      width: 58,
      height: 36,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        textAlign: TextAlign.center,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(vertical: 6),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: _hasError ? Colors.red : Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: _hasError ? Colors.red : AppColors.primary, width: 1.5),
          ),
        ),
        onChanged: (text) {
          final trimmed = text.trim();
          final val = trimmed.isEmpty ? 0.0 : (double.tryParse(trimmed) ?? -1.0);
          if (val >= 0 && val <= widget.max) {
            if (_hasError) setState(() => _hasError = false);
            widget.onChanged(val);
          } else {
            if (!_hasError) setState(() => _hasError = true);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('0 - ${widget.max.toStringAsFixed(0)}'),
                  duration: const Duration(seconds: 1),
                  backgroundColor: Colors.orange.shade700,
                ),
              );
          }
        },
      ),
    );
  }
}
