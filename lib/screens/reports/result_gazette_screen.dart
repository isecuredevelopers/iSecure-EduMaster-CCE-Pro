import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/constants/app_colors.dart';
import '../../core/services/pdf_helper.dart';
import '../../data/models/student_model.dart';
import '../../data/models/subject_model.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/school_logo_widget.dart';

class ResultGazetteScreen extends StatelessWidget {
  const ResultGazetteScreen({super.key});

  String _gradeFromPct(double pct) {
    if (pct >= 91) return 'अ-1';
    if (pct >= 81) return 'अ-2';
    if (pct >= 71) return 'ब-1';
    if (pct >= 61) return 'ब-2';
    if (pct >= 51) return 'क-1';
    if (pct >= 41) return 'क-2';
    if (pct >= 33) return 'ड';
    if (pct >= 21) return 'ई-1';
    return 'ई-2';
  }

  ({
    double totalSum,
    double pct,
    String grade,
    bool hasMarks,
    bool isPassed,
    List<String> subjectGrades,
  }) _calculateStudentSummary(
    AppStateProvider state,
    StudentModel stu,
    List<SubjectModel> subjects,
  ) {
    double totalSum = 0;
    double maxPossible = 0;
    bool anyMarks = false;
    final grades = <String>[];

    for (final sub in subjects) {
      final eval = state.findEvaluation(stu.id, state.selectedSemester, sub.subjectCode);
      final hasSubMarks = eval != null && eval.tet > 0;
      if (hasSubMarks) anyMarks = true;
      if (!sub.isGradedOnly) {
        totalSum += eval?.tet ?? 0;
        maxPossible += sub.totalMax;
      }
      grades.add(hasSubMarks ? eval.grade : '-');
    }

    final pct = maxPossible > 0 ? (totalSum / maxPossible) * 100 : 0.0;
    final overallGrade = anyMarks ? _gradeFromPct(pct) : '-';
    final isPassed = anyMarks && pct >= state.school.minPassingPercentage;

    return (
      totalSum: totalSum,
      pct: pct,
      grade: overallGrade,
      hasMarks: anyMarks,
      isPassed: isPassed,
      subjectGrades: grades,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final currentUser = state.currentUser;
    final isBlocked = (currentUser?.isStudent ?? false) || (currentUser?.isPeon ?? false);
    final isMobile = MediaQuery.of(context).size.width < 720;

    if (isBlocked) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('वार्षिक निकाल पत्रक (Result Gazette)')),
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

    final students = state.filteredStudents;
    final subjects = state.currentStdSubjects;
    final school = state.school;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'वार्षिक निकाल पत्रक (Result Gazette): इ. ${state.selectedStd} (${state.selectedDiv})',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (students.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(right: isMobile ? 10 : 20),
              child: ElevatedButton.icon(
                onPressed: () => _printGazette(context, state, students, subjects),
                icon: const Icon(Icons.print, size: 18),
                label: Text(isMobile ? 'PDF' : 'निकाल पत्रक प्रिंट करा (Print Gazette)'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            )
        ],
      ),
      body: students.isEmpty
          ? const Center(child: Text('या वर्गात विद्यार्थी नाहीत.'))
          : Padding(
              padding: EdgeInsets.all(isMobile ? 12 : 24),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(isMobile ? 12 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SchoolLogoWidget(
                            logoUrl: school.logoUrl,
                            size: isMobile ? 38 : 46,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (school.sansthaName.trim().isNotEmpty)
                                  Text(
                                    school.sansthaName,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                const SizedBox(height: 2),
                                Text(
                                  school.schoolName,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: isMobile ? 15 : 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'वार्षिक सर्वकष निकाल पत्रक • ${state.currentYear.yearName} • इयत्ता: ${state.selectedStd} (${state.selectedDiv}) • सत्र ${state.selectedSemester}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),

                      // Result Grid
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                                columnSpacing: 14,
                                dataRowMinHeight: 46,
                                dataRowMaxHeight: 54,
                                columns: [
                                  const DataColumn(label: Text('हजेरी क्र.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  const DataColumn(label: Text('दाखला क्र.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  const DataColumn(label: Text('विद्यार्थ्याचे नाव', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  const DataColumn(label: Text('जन्मतारीख', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  ...subjects.map((sub) => DataColumn(
                                        label: Text(
                                          sub.shortName,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                                        ),
                                      )),
                                  const DataColumn(label: Text('एकूण गुण\n(Total)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  const DataColumn(label: Text('टक्के\n(%)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  const DataColumn(label: Text('एकूण श्रेणी\n(Grade)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  const DataColumn(label: Text('वार्षिक निकाल\n(Result)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                ],
                                rows: students.map((stu) {
                                  final rollNo = stu.getRollNo(state.selectedSemester);
                                  final dobStr = DateFormat('dd/MM/yy').format(stu.dateOfBirth);
                                  final summary = _calculateStudentSummary(state, stu, subjects);

                                  return DataRow(
                                    cells: [
                                      DataCell(Center(child: Text('$rollNo', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
                                      DataCell(Text(stu.grNo, style: const TextStyle(fontSize: 11))),
                                      DataCell(
                                        SizedBox(
                                          width: 170,
                                          child: Text(stu.studentNameMr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                                        ),
                                      ),
                                      DataCell(Text(dobStr, style: const TextStyle(fontSize: 11))),
                                      ...summary.subjectGrades.map(
                                        (g) => DataCell(
                                          Center(
                                            child: Text(
                                              g,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                                color: g == '-' ? AppColors.textMuted : AppColors.getGradeColor(g),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      DataCell(Center(child: Text(summary.hasMarks ? summary.totalSum.toStringAsFixed(0) : '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
                                      DataCell(Center(child: Text(summary.hasMarks ? '${summary.pct.toStringAsFixed(1)}%' : '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
                                      DataCell(
                                        Center(
                                          child: summary.grade == '-'
                                              ? const Text('-', style: TextStyle(fontSize: 11, color: AppColors.textMuted))
                                              : Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.getGradeColor(summary.grade).withOpacity(0.15),
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    summary.grade,
                                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.getGradeColor(summary.grade)),
                                                  ),
                                                ),
                                        ),
                                      ),
                                      DataCell(
                                        Center(
                                          child: Text(
                                            !summary.hasMarks
                                                ? 'प्रलंबित'
                                                : (summary.isPassed ? 'उत्तीर्ण (पात्र)' : 'प्रयत्नांची गरज'),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: !summary.hasMarks
                                                  ? Colors.orange.shade700
                                                  : (summary.isPassed ? AppColors.gradeA1 : AppColors.gradeD),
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
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Future<void> _printGazette(
    BuildContext context,
    AppStateProvider state,
    List<StudentModel> students,
    List<SubjectModel> subjects,
  ) async {
    try {
      final theme = await PdfHelper.buildTheme();
      final pdf = pw.Document(theme: theme);
      final headers = [
        'हजेरी',
        'GR क्र.',
        'विद्यार्थ्याचे नाव',
        ...subjects.map((s) => s.shortName),
        'एकूण',
        '%',
        'श्रेणी',
        'निकाल',
      ];
      final rows = students.map((stu) {
        final summary = _calculateStudentSummary(state, stu, subjects);
        return [
          '${stu.getRollNo(state.selectedSemester)}',
          stu.grNo,
          stu.studentNameMr,
          ...summary.subjectGrades,
          summary.hasMarks ? summary.totalSum.toStringAsFixed(0) : '-',
          summary.hasMarks ? '${summary.pct.toStringAsFixed(1)}%' : '-',
          summary.grade,
          !summary.hasMarks ? 'प्रलंबित' : (summary.isPassed ? 'उत्तीर्ण' : 'प्रयत्न'),
        ];
      }).toList();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.all(20),
          header: (ctx) => pw.Column(
            children: [
              pw.Center(
                child: pw.Text(
                  state.school.schoolName,
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'वार्षिक निकाल पत्रक • ${state.currentYear.yearName} • इयत्ता ${state.selectedStd} (${state.selectedDiv}) • सत्र ${state.selectedSemester}',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
              ),
              pw.SizedBox(height: 8),
            ],
          ),
          build: (pw.Context ctx) => [
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
              cellStyle: const pw.TextStyle(fontSize: 7.5),
              headers: headers,
              data: rows,
            ),
          ],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'Result_Gazette_Std_${state.selectedStd}.pdf',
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
