import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_translations.dart';
import '../../data/models/attendance_model.dart';
import '../../data/models/student_model.dart';
import '../../providers/app_state_provider.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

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
    final isMobile = MediaQuery.of(context).size.width < 700;

    if (isPeon) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            context.tr('nav_attendance'),
            overflow: TextOverflow.ellipsis,
          ),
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
                    'या विभागासाठी प्रवेश अनुमती नाही.',
                    'Access to attendance entry is restricted for this role.',
                    'इस भूमिका के लिए उपस्थिति अनुभाग प्रतिबंधित है।',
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

    final List<StudentModel> students = isStudent
        ? (state.currentStudent != null ? [state.currentStudent!] : <StudentModel>[])
        : state.filteredStudents;

    final int headerStd = isStudent && students.isNotEmpty
        ? students.first.standard
        : state.selectedStd;
    final String headerDiv = isStudent && students.isNotEmpty
        ? students.first.division
        : state.selectedDiv;
    final bool canEdit = !isStudent && state.canEditStudentRecord(state.selectedStd, state.selectedDiv);
    final wd = state.workingDays;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.trParams('attendance_header', {
            'std': '$headerStd',
            'div': headerDiv,
            'year': state.currentYear.yearName,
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
                      content: Text(context.trRead('attendance_saved_toast')),
                      backgroundColor: AppColors.gradeA1,
                    ),
                  );
                },
                icon: const Icon(Icons.save, size: 18),
                label: Text(
                  isMobile ? context.tr('save_btn') : context.tr('save_attendance_btn'),
                ),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            )
        ],
      ),
      body: students.isEmpty
          ? Center(child: Text(context.tr('no_students_short')))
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
                        headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                        columnSpacing: 12,
                        dataRowMinHeight: 48,
                        dataRowMaxHeight: 56,
                        columns: [
                          DataColumn(label: Text(context.tr('col_roll_no'), style: const TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text(context.tr('col_student_short_name'), style: const TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('${context.tr('m_jun')}\n(${wd.jun})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_jul')}\n(${wd.jul})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_aug')}\n(${wd.aug})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_sep')}\n(${wd.sep})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_oct')}\n(${wd.oct})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text(context.tr('att_sem1_total'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.teal, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_nov')}\n(${wd.nov})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_dec')}\n(${wd.dec})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_jan')}\n(${wd.jan})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_feb')}\n(${wd.feb})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_mar')}\n(${wd.mar})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('${context.tr('m_apr')}\n(${wd.apr})', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text(context.tr('att_sem2_total'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 11))),
                          DataColumn(label: Text(context.tr('att_yearly_total'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text(context.tr('att_pct_col'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        ],
                        rows: students.map((stu) {
                          final att = state.findAttendance(stu.id) ??
                              AttendanceModel(
                                id: 'att_${stu.id}',
                                schoolId: state.school.id,
                                academicYearId: state.currentYear.id,
                                studentId: stu.id,
                                standard: stu.standard,
                                division: stu.division,
                              );
                          final rollNo = stu.getRollNo(state.selectedSemester);
                          final pct = wd.grandTotal > 0 ? (att.grandTotal / wd.grandTotal) * 100 : 0.0;
                          final rowCanEdit = canEdit && state.canEditStudentRecord(stu.standard, stu.division);
                          final displayName = lang == AppTranslations.english && stu.studentNameEn.trim().isNotEmpty
                              ? stu.studentNameEn
                              : stu.studentNameMr;

                          return DataRow(
                            cells: [
                              DataCell(Center(child: Text('$rollNo', style: const TextStyle(fontWeight: FontWeight.bold)))),
                              DataCell(
                                SizedBox(
                                  width: 160,
                                  child: Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                                ),
                              ),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_jun', att.jun, wd.jun, rowCanEdit, (v) { att.jun = v; state.updateAttendance(att); })),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_jul', att.jul, wd.jul, rowCanEdit, (v) { att.jul = v; state.updateAttendance(att); })),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_aug', att.aug, wd.aug, rowCanEdit, (v) { att.aug = v; state.updateAttendance(att); })),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_sep', att.sep, wd.sep, rowCanEdit, (v) { att.sep = v; state.updateAttendance(att); })),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_oct', att.oct, wd.oct, rowCanEdit, (v) { att.oct = v; state.updateAttendance(att); })),
                              DataCell(
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(color: AppColors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                    child: Text('${att.sem1Total}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.teal)),
                                  ),
                                ),
                              ),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_nov', att.nov, wd.nov, rowCanEdit, (v) { att.nov = v; state.updateAttendance(att); })),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_dec', att.dec, wd.dec, rowCanEdit, (v) { att.dec = v; state.updateAttendance(att); })),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_jan', att.jan, wd.jan, rowCanEdit, (v) { att.jan = v; state.updateAttendance(att); })),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_feb', att.feb, wd.feb, rowCanEdit, (v) { att.feb = v; state.updateAttendance(att); })),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_mar', att.mar, wd.mar, rowCanEdit, (v) { att.mar = v; state.updateAttendance(att); })),
                              DataCell(_buildDayCell('att_${state.currentYear.id}_${stu.id}_apr', att.apr, wd.apr, rowCanEdit, (v) { att.apr = v; state.updateAttendance(att); })),
                              DataCell(
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                    child: Text('${att.sem2Total}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                  ),
                                ),
                              ),
                              DataCell(Center(child: Text('${att.grandTotal}', style: const TextStyle(fontWeight: FontWeight.bold)))),
                              DataCell(
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: pct >= 75 ? AppColors.gradeA1.withOpacity(0.12) : AppColors.gradeD.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '${pct.toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: pct >= 75 ? AppColors.gradeA1 : AppColors.gradeD,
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
    );
  }

  Widget _buildDayCell(
    String cellKey,
    int value,
    int max,
    bool canEdit,
    ValueChanged<int> onChanged,
  ) {
    if (!canEdit) {
      return Center(
        child: Text(
          '$value',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      );
    }

    return _AttendanceDayField(
      key: ValueKey(cellKey),
      value: value,
      max: max,
      onChanged: onChanged,
    );
  }
}

class _AttendanceDayField extends StatefulWidget {
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  const _AttendanceDayField({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  State<_AttendanceDayField> createState() => _AttendanceDayFieldState();
}

class _AttendanceDayFieldState extends State<_AttendanceDayField> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value > 0 ? '${widget.value}' : '');
  }

  @override
  void didUpdateWidget(covariant _AttendanceDayField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus && oldWidget.value != widget.value) {
      _controller.text = widget.value > 0 ? '${widget.value}' : '';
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
      width: 46,
      height: 34,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(color: _hasError ? Colors.red : Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(color: _hasError ? Colors.red : AppColors.primary, width: 1.5),
          ),
        ),
        onChanged: (text) {
          final v = text.trim().isEmpty ? 0 : (int.tryParse(text.trim()) ?? -1);
          if (v >= 0 && v <= widget.max) {
            if (_hasError) setState(() => _hasError = false);
            widget.onChanged(v);
          } else {
            if (!_hasError) setState(() => _hasError = true);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('0 - ${widget.max}'),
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
