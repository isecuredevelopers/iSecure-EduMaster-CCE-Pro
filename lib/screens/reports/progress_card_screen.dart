import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/constants/app_colors.dart';
import '../../core/services/pdf_helper.dart';
import '../../data/models/attendance_model.dart';
import '../../data/models/student_model.dart';
import '../../data/models/subject_model.dart';
import '../../data/models/working_days_model.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/school_logo_widget.dart';

class ProgressCardScreen extends StatefulWidget {
  const ProgressCardScreen({super.key});

  @override
  State<ProgressCardScreen> createState() => _ProgressCardScreenState();
}

class _ProgressCardScreenState extends State<ProgressCardScreen> {
  String? _selectedStudentId;

  ({double totalObtained, double totalMax, double avgPct, bool hasMarks, bool isPassed})
      _computeResult(
    AppStateProvider state,
    StudentModel student,
    List<SubjectModel> subjects,
  ) {
    double obtained = 0;
    double maxPossible = 0;
    for (final sub in subjects) {
      if (sub.isGradedOnly) continue;
      final e1 = state.findEvaluation(student.id, 1, sub.subjectCode);
      final e2 = state.findEvaluation(student.id, 2, sub.subjectCode);
      final e = (e2 != null && e2.tet > 0) ? e2 : (e1 != null && e1.tet > 0 ? e1 : null);
      if (e != null) {
        obtained += e.tet;
        maxPossible += sub.totalMax;
      }
    }
    if (maxPossible <= 0) {
      return (
        totalObtained: 0,
        totalMax: 0,
        avgPct: 0,
        hasMarks: false,
        isPassed: false,
      );
    }
    final pct = (obtained / maxPossible) * 100;
    return (
      totalObtained: obtained,
      totalMax: maxPossible,
      avgPct: pct,
      hasMarks: true,
      isPassed: pct >= state.school.minPassingPercentage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final currentUser = state.currentUser;
    final isStudent = currentUser?.isStudent ?? false;
    final isPeon = currentUser?.isPeon ?? false;
    final isMobile = MediaQuery.of(context).size.width < 860;

    if (isPeon) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('प्रगती पुस्तक (Student Progress Report)')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 52, color: Colors.redAccent),
                SizedBox(height: 12),
                Text(
                  'या विभागासाठी प्रवेश अनुमती नाही.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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

    final StudentModel? student = students.isEmpty
        ? null
        : students.firstWhere(
            (s) => s.id == _selectedStudentId,
            orElse: () => students.first,
          );
    if (student != null && _selectedStudentId != student.id) {
      _selectedStudentId = student.id;
    }

    final int displayStd = student?.standard ?? state.selectedStd;
    final String displayDiv = student?.division ?? state.selectedDiv;
    final subjects = student != null
        ? state.subjects.where((s) => s.isApplicableForStd(student.standard)).toList()
        : state.currentStdSubjects;
    final note = student != null
        ? state.findDescriptiveNote(student.id, state.selectedSemester)
        : null;
    final att = student != null ? state.findAttendance(student.id) : null;
    final wd = state.workingDays;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'प्रगती पुस्तक (Progress Report): इ. $displayStd तुकडी $displayDiv',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (student != null)
            Padding(
              padding: EdgeInsets.only(right: isMobile ? 10 : 20),
              child: ElevatedButton.icon(
                onPressed: () => _printReportCard(context, state, student, subjects, wd),
                icon: const Icon(Icons.print, size: 18),
                label: Text(isMobile ? 'PDF' : 'प्रगती पुस्तक प्रिंट करा (Print PDF)'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            )
        ],
      ),
      body: students.isEmpty || student == null
          ? const Center(child: Text('या वर्गात विद्यार्थी नाहीत.'))
          : LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 860;
                final reportCard = _buildReportPreview(
                  context,
                  state,
                  student,
                  subjects,
                  note?.s10,
                  note?.s11,
                  note?.s12,
                  note?.s13,
                  att,
                  wd,
                  narrow,
                );

                if (narrow) {
                  return Column(
                    children: [
                      if (!isStudent) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          color: Colors.white,
                          child: DropdownButtonFormField<String>(
                            value: student.id,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'विद्यार्थी निवडा (${students.length})',
                              isDense: true,
                              border: const OutlineInputBorder(),
                            ),
                            items: students.map((stu) {
                              return DropdownMenuItem(
                                value: stu.id,
                                child: Text(
                                  '${stu.getRollNo(state.selectedSemester)}. ${stu.studentNameMr} (GR: ${stu.grNo})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedStudentId = val);
                            },
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                      Expanded(child: reportCard),
                    ],
                  );
                }

                return Row(
                  children: [
                    if (!isStudent) ...[
                      Container(
                        width: 280,
                        color: Colors.white,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              color: const Color(0xFFF1F5F9),
                              child: Row(
                                children: [
                                  const Icon(Icons.person, size: 18, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'विद्यार्थी निवडा (${students.length})',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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
                                  final isSelected = stu.id == student.id;
                                  final rollNo = stu.getRollNo(state.selectedSemester);

                                  return ListTile(
                                    selected: isSelected,
                                    selectedTileColor: AppColors.primary.withOpacity(0.08),
                                    dense: true,
                                    leading: CircleAvatar(
                                      radius: 14,
                                      backgroundColor: isSelected ? AppColors.primary : const Color(0xFFE2E8F0),
                                      child: Text(
                                        '$rollNo',
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : AppColors.textPrimary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      stu.studentNameMr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                        color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                        fontSize: 12,
                                      ),
                                    ),
                                    subtitle: Text('GR: ${stu.grNo}', style: const TextStyle(fontSize: 10)),
                                    onTap: () => setState(() => _selectedStudentId = stu.id),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const VerticalDivider(width: 1),
                    ],
                    Expanded(child: reportCard),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildReportPreview(
    BuildContext context,
    AppStateProvider state,
    StudentModel student,
    List<SubjectModel> subjects,
    String? s10,
    String? s11,
    String? s12,
    String? s13,
    AttendanceModel? att,
    WorkingDaysModel wd,
    bool narrow,
  ) {
    final school = state.school;
    final att1 = att?.sem1Total ?? 0;
    final att2 = att?.sem2Total ?? 0;
    final attTotal = att?.grandTotal ?? 0;
    final wdTotal = wd.grandTotal;
    final attPct = wdTotal > 0 ? (attTotal / wdTotal) * 100 : 0.0;
    final result = _computeResult(state, student, subjects);

    final String resultText;
    final Color resultColor;
    final IconData resultIcon;
    if (!result.hasMarks) {
      resultText = 'वार्षिक निकाल: मूल्यांकन प्रलंबित (Evaluation Pending)';
      resultColor = Colors.orange.shade700;
      resultIcon = Icons.hourglass_bottom_rounded;
    } else if (result.isPassed) {
      resultText = 'वार्षिक निकाल: वरच्या वर्गात जाण्यास पात्र (Promoted to Next Standard)';
      resultColor = AppColors.gradeA1;
      resultIcon = Icons.check_circle;
    } else {
      resultText = 'वार्षिक निकाल: सुधारणा आवश्यक (Needs Improvement)';
      resultColor = AppColors.gradeD;
      resultIcon = Icons.info_outline;
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(narrow ? 12 : 24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 820),
          padding: EdgeInsets.all(narrow ? 14 : 28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Banner
              Container(
                padding: EdgeInsets.all(narrow ? 12 : 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SchoolLogoWidget(
                          logoUrl: school.logoUrl,
                          size: narrow ? 42 : 54,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            children: [
                              if (school.sansthaName.trim().isNotEmpty)
                                Text(
                                  school.sansthaName,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                                ),
                              const SizedBox(height: 2),
                              Text(
                                school.schoolName,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: narrow ? 16 : 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${school.address} • U-DISE: ${school.udiseCode} • माध्यम: ${school.medium}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'सातत्यपूर्ण सर्वकष मूल्यमापन - प्रगती पुस्तक (${state.currentYear.yearName})',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Student Info Strip (responsive Wrap)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Wrap(
                  spacing: 18,
                  runSpacing: 10,
                  children: [
                    _buildInfoItem('विद्यार्थ्याचे नाव', student.studentNameMr, isBold: true, width: narrow ? 240 : 200),
                    _buildInfoItem('हजेरी क्र.', '${student.getRollNo(state.selectedSemester)}', isBold: true, width: 100),
                    _buildInfoItem('दाखला क्र. (GR)', student.grNo, isBold: true, width: 120),
                    _buildInfoItem('इयत्ता व तुकडी', 'इ. ${student.standard} (${student.division})', isBold: true, width: 120),
                    _buildInfoItem('आईचे नाव', student.motherName, width: 160),
                    _buildInfoItem('वडिलांचे नाव', student.fatherName, width: 160),
                    _buildInfoItem('जन्मतारीख', DateFormat('dd/MM/yyyy').format(student.dateOfBirth), width: 120),
                    _buildInfoItem('जात प्रवर्ग', student.casteCategory, width: 100),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Scrollable Evaluation Table for small screens
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 680,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          color: Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                          border: Border(
                            top: BorderSide(color: AppColors.border),
                            left: BorderSide(color: AppColors.border),
                            right: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              flex: 25,
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  'विषय (Subjects)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                              ),
                            ),
                            Container(width: 1, height: 32, color: AppColors.border),
                            Expanded(
                              flex: 48,
                              child: Container(
                                color: AppColors.primary.withOpacity(0.08),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: const Text(
                                  'प्रथम सत्र (सत्र १)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                              ),
                            ),
                            Container(width: 1, height: 32, color: AppColors.border),
                            Expanded(
                              flex: 48,
                              child: Container(
                                color: AppColors.teal.withOpacity(0.08),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: const Text(
                                  'द्वितीय सत्र (सत्र २)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.teal),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Table(
                        border: TableBorder.all(color: AppColors.border, width: 1),
                        columnWidths: const {
                          0: FlexColumnWidth(2.5),
                          1: FlexColumnWidth(1.2),
                          2: FlexColumnWidth(1.2),
                          3: FlexColumnWidth(1.2),
                          4: FlexColumnWidth(1.2),
                          5: FlexColumnWidth(1.2),
                          6: FlexColumnWidth(1.2),
                          7: FlexColumnWidth(1.2),
                          8: FlexColumnWidth(1.2),
                        },
                        children: [
                          TableRow(
                            decoration: const BoxDecoration(color: Color(0xFFF1F5F9)),
                            children: [
                              _buildTableHeaderSubCell('विषयाचे नाव'),
                              _buildTableHeaderSubCell('आकारिक'),
                              _buildTableHeaderSubCell('संकलित'),
                              _buildTableHeaderSubCell('एकूण'),
                              _buildTableHeaderSubCell('श्रेणी'),
                              _buildTableHeaderSubCell('आकारिक'),
                              _buildTableHeaderSubCell('संकलित'),
                              _buildTableHeaderSubCell('एकूण'),
                              _buildTableHeaderSubCell('श्रेणी'),
                            ],
                          ),
                          ...subjects.map((sub) {
                            final e1 = state.findEvaluation(student.id, 1, sub.subjectCode);
                            final e2 = state.findEvaluation(student.id, 2, sub.subjectCode);

                            return TableRow(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  child: Text(sub.shortName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                                ),
                                _buildTableCell(e1 != null && e1.fet > 0 ? e1.fet.toStringAsFixed(0) : '-'),
                                _buildTableCell(e1 != null && e1.set > 0 ? e1.set.toStringAsFixed(0) : '-'),
                                _buildTableCell(e1 != null && e1.tet > 0 ? e1.tet.toStringAsFixed(0) : '-', isBold: true),
                                _buildGradeCell(e1 != null && e1.tet > 0 ? e1.grade : '-'),
                                _buildTableCell(e2 != null && e2.fet > 0 ? e2.fet.toStringAsFixed(0) : '-'),
                                _buildTableCell(e2 != null && e2.set > 0 ? e2.set.toStringAsFixed(0) : '-'),
                                _buildTableCell(e2 != null && e2.tet > 0 ? e2.tet.toStringAsFixed(0) : '-', isBold: true),
                                _buildGradeCell(e2 != null && e2.tet > 0 ? e2.grade : '-'),
                              ],
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Descriptive Remarks Section
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'वर्णनात्मक नोंदी (Descriptive Remarks):',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                    ),
                    const SizedBox(height: 8),
                    _buildRemarkBullet('विशेष प्रगती', s10?.trim().isNotEmpty == true ? s10! : '-'),
                    _buildRemarkBullet('आवड / छंद', s11?.trim().isNotEmpty == true ? s11! : '-'),
                    _buildRemarkBullet('सुधारणा आवश्यक', s12?.trim().isNotEmpty == true ? s12! : '-'),
                    _buildRemarkBullet('व्यक्तिमत्त्व गुणविशेष', s13?.trim().isNotEmpty == true ? s13! : '-'),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Attendance & Physical Attributes
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Wrap(
                      spacing: 18,
                      runSpacing: 8,
                      children: [
                        _buildMiniStat('सत्र १ उपस्थिती', '$att1 / ${wd.sem1Total} दिवस'),
                        _buildMiniStat('सत्र २ उपस्थिती', '$att2 / ${wd.sem2Total} दिवस'),
                        _buildMiniStat('वार्षिक हजेरी', '$attTotal / $wdTotal (${attPct.toStringAsFixed(0)}%)'),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Wrap(
                      spacing: 18,
                      runSpacing: 8,
                      children: [
                        _buildMiniStat('उंची (Height)', student.heightSem1 != null ? '${student.heightSem1} सेमी' : '-'),
                        _buildMiniStat('वजन (Weight)', student.weightSem1 != null ? '${student.weightSem1} किग्रॅ' : '-'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Result Statement Banner
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                decoration: BoxDecoration(
                  color: resultColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: resultColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(resultIcon, color: resultColor, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        resultText,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: resultColor),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                state.currentYear.reopeningMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 28),

              // Signature Placeholders
              Wrap(
                alignment: WrapAlignment.spaceAround,
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildSignatureBox('वर्गशिक्षक स्वाक्षरी\n(Class Teacher)'),
                  _buildSignatureBox('पालक स्वाक्षरी\n(Parents Sign)'),
                  _buildSignatureBox('मुख्याध्यापक स्वाक्षरी व शिक्का\n(Headmaster Seal)'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, {bool isBold = false, double width = 140}) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeaderSubCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildTableCell(String text, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 11, fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
      ),
    );
  }

  Widget _buildGradeCell(String grade) {
    if (grade == '-') {
      return _buildTableCell('-');
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.getGradeColor(grade).withOpacity(0.15),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            grade,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.getGradeColor(grade),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRemarkBullet(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$title: ', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
          Expanded(child: Text(desc, style: const TextStyle(fontSize: 11))),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
      ],
    );
  }

  Widget _buildSignatureBox(String label) {
    return Column(
      children: [
        Container(width: 130, height: 1, color: Colors.black26),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Future<void> _printReportCard(
    BuildContext context,
    AppStateProvider state,
    StudentModel student,
    List<SubjectModel> subjects,
    WorkingDaysModel wd,
  ) async {
    try {
      final theme = await PdfHelper.buildTheme();
      final pdf = pw.Document(theme: theme);
      final note = state.findDescriptiveNote(student.id, state.selectedSemester);
      final att = state.findAttendance(student.id);
      final result = _computeResult(state, student, subjects);
      final attTotal = att?.grandTotal ?? 0;
      final attPct = wd.grandTotal > 0 ? (attTotal / wd.grandTotal) * 100 : 0.0;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (pw.Context ctx) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Center(
                  child: pw.Text(
                    state.school.schoolName,
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    'U-DISE: ${state.school.udiseCode} | प्रगती पुस्तक: ${state.currentYear.yearName}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ),
                pw.Divider(),
                pw.Text(
                  'विद्यार्थी: ${student.studentNameMr} | हजेरी क्र.: ${student.getRollNo(state.selectedSemester)} | GR: ${student.grNo}',
                  style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  'इयत्ता: ${student.standard} (${student.division}) | जन्मतारीख: ${DateFormat('dd/MM/yyyy').format(student.dateOfBirth)}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.SizedBox(height: 10),
                pw.TableHelper.fromTextArray(
                  headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                  cellStyle: const pw.TextStyle(fontSize: 8.5),
                  headers: ['विषय', 'सत्र १ आ.', 'सत्र १ सं.', 'सत्र १ एकूण', 'सत्र १ श्रेणी', 'सत्र २ आ.', 'सत्र २ सं.', 'सत्र २ एकूण', 'सत्र २ श्रेणी'],
                  data: subjects.map((sub) {
                    final e1 = state.findEvaluation(student.id, 1, sub.subjectCode);
                    final e2 = state.findEvaluation(student.id, 2, sub.subjectCode);
                    return [
                      sub.shortName,
                      e1 != null && e1.fet > 0 ? e1.fet.toStringAsFixed(0) : '-',
                      e1 != null && e1.set > 0 ? e1.set.toStringAsFixed(0) : '-',
                      e1 != null && e1.tet > 0 ? e1.tet.toStringAsFixed(0) : '-',
                      e1 != null && e1.tet > 0 ? e1.grade : '-',
                      e2 != null && e2.fet > 0 ? e2.fet.toStringAsFixed(0) : '-',
                      e2 != null && e2.set > 0 ? e2.set.toStringAsFixed(0) : '-',
                      e2 != null && e2.tet > 0 ? e2.tet.toStringAsFixed(0) : '-',
                      e2 != null && e2.tet > 0 ? e2.grade : '-',
                    ];
                  }).toList(),
                ),
                pw.SizedBox(height: 10),
                pw.Text('वर्णनात्मक नोंदी:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                pw.Text('• विशेष प्रगती: ${note?.s10 ?? "-"}', style: const pw.TextStyle(fontSize: 9)),
                pw.Text('• आवड / छंद: ${note?.s11 ?? "-"}', style: const pw.TextStyle(fontSize: 9)),
                pw.Text('• सुधारणा आवश्यक: ${note?.s12 ?? "-"}', style: const pw.TextStyle(fontSize: 9)),
                pw.Text('• व्यक्तिमत्त्व गुणविशेष: ${note?.s13 ?? "-"}', style: const pw.TextStyle(fontSize: 9)),
                pw.SizedBox(height: 8),
                pw.Text(
                  'उपस्थिती: $attTotal / ${wd.grandTotal} दिवस (${attPct.toStringAsFixed(0)}%) | उंची: ${student.heightSem1 ?? "-"} सेमी | वजन: ${student.weightSem1 ?? "-"} किग्रॅ',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  !result.hasMarks
                      ? 'वार्षिक निकाल: मूल्यांकन प्रलंबित'
                      : (result.isPassed
                          ? 'वार्षिक निकाल: वरच्या वर्गात जाण्यास पात्र (Promoted)'
                          : 'वार्षिक निकाल: सुधारणा आवश्यक'),
                  style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 6),
                pw.Text(state.currentYear.reopeningMessage, style: const pw.TextStyle(fontSize: 9)),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('वर्गशिक्षक स्वाक्षरी', style: const pw.TextStyle(fontSize: 9)),
                    pw.Text('पालक स्वाक्षरी', style: const pw.TextStyle(fontSize: 9)),
                    pw.Text('मुख्याध्यापक स्वाक्षरी', style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              ],
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'Progress_Card_${student.grNo}.pdf',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
