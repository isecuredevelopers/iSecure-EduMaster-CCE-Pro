import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_translations.dart';
import '../../core/services/pdf_helper.dart';
import '../../data/models/student_model.dart';
import '../../providers/app_state_provider.dart';

class StudentIdCardsScreen extends StatefulWidget {
  const StudentIdCardsScreen({super.key});

  @override
  State<StudentIdCardsScreen> createState() => _StudentIdCardsScreenState();
}

class _StudentIdCardsScreenState extends State<StudentIdCardsScreen> {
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
    final school = state.school;
    final isMobile = MediaQuery.of(context).size.width < 650;

    if (isPeon) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            _tr(
              lang,
              'विद्यार्थी डिजिटल ओळखपत्र जनरेटर (Student ID Cards)',
              'Student Digital ID Cards',
              'विद्यार्थी डिजिटल पहचान पत्र',
            ),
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
                    'Access to Student ID Cards is restricted for this role.',
                    'इस भूमिका के लिए पहचान पत्र अनुभाग प्रतिबंधित है।',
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.badge, color: Colors.blueAccent, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _tr(
                  lang,
                  'विद्यार्थी डिजिटल ओळखपत्र जनरेटर (Student ID Cards)',
                  'Student Digital ID Cards',
                  'विद्यार्थी डिजिटल पहचान पत्र',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 20, vertical: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.print, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              _tr(
                                lang,
                                'इयत्ता $headerStd वी (तुकडी $headerDiv) - एकूण विद्यार्थी: ${students.length}',
                                'Std $headerStd (Div $headerDiv) - Total Students: ${students.length}',
                                'कक्षा $headerStd (टुकड़ी $headerDiv) - कुल विद्यार्थी: ${students.length}',
                              ),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.print, size: 18),
                        label: Text(
                          _tr(
                            lang,
                            'ओळखपत्रे प्रिंट करा (A4 Sheet)',
                            'Print ID Cards (A4 PDF)',
                            'पहचान पत्र प्रिंट करें (A4 PDF)',
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        onPressed: students.isEmpty
                            ? null
                            : () => _printAllIdCards(state, students, headerStd),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: students.isEmpty
                  ? Center(
                      child: Text(
                        _tr(
                          lang,
                          'या वर्गात अद्याप विद्यार्थी नाहीत.',
                          'No students found in this class.',
                          'इस कक्षा में अभी कोई विद्यार्थी नहीं है।',
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final crossAxisCount = width < 620
                            ? 1
                            : width < 1020
                                ? 2
                                : 3;
                        return GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            mainAxisExtent: 205,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          itemCount: students.length,
                          itemBuilder: (context, index) {
                            final s = students[index];
                            return Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(color: Color(0xFF1E3A8A), width: 1.5),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      color: const Color(0xFF1E3A8A),
                                      child: Row(
                                        children: [
                                          const CircleAvatar(
                                            radius: 12,
                                            backgroundColor: Colors.white,
                                            child: Icon(Icons.school, size: 14, color: Color(0xFF1E3A8A)),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  school.schoolName,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                                                ),
                                                Text(
                                                  'U-DISE: ${school.udiseCode} | ${school.blockTaluka}, ${school.district}',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(color: Colors.white70, fontSize: 8.5),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 60,
                                              height: 76,
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade50,
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: Colors.blue.shade200),
                                              ),
                                              child: const Icon(Icons.person, size: 42, color: Colors.blueGrey),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                                children: [
                                                  Text(
                                                    s.studentNameMr,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E3A8A)),
                                                  ),
                                                  if (s.studentNameEn.trim().isNotEmpty)
                                                    Text(
                                                      s.studentNameEn,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(fontSize: 10.5, color: Colors.black54),
                                                    ),
                                                  Wrap(
                                                    spacing: 8,
                                                    children: [
                                                      Text(
                                                        _tr(lang, 'इयत्ता: ${s.standard} (${s.division})', 'Std: ${s.standard} (${s.division})', 'कक्षा: ${s.standard} (${s.division})'),
                                                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
                                                      ),
                                                      Text(
                                                        _tr(lang, 'हजेरी क्र.: ${s.getRollNo(state.selectedSemester)}', 'Roll No: ${s.getRollNo(state.selectedSemester)}', 'रोल नं.: ${s.getRollNo(state.selectedSemester)}'),
                                                        style: const TextStyle(fontSize: 10.5),
                                                      ),
                                                    ],
                                                  ),
                                                  Text(
                                                    _tr(
                                                      lang,
                                                      'जी.आर. क्र.: ${s.grNo} | जन्म: ${DateFormat("dd/MM/yyyy").format(s.dateOfBirth)}',
                                                      'G.R.: ${s.grNo} | DOB: ${DateFormat("dd/MM/yyyy").format(s.dateOfBirth)}',
                                                      'जी.आर.: ${s.grNo} | जन्म: ${DateFormat("dd/MM/yyyy").format(s.dateOfBirth)}',
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontSize: 10),
                                                  ),
                                                  Text(
                                                    _tr(
                                                      lang,
                                                      'पालक: ${s.fatherName} | मो.: ${s.mobileNo.isNotEmpty ? s.mobileNo : school.contactPhone}',
                                                      'Parent: ${s.fatherName} | Mob: ${s.mobileNo.isNotEmpty ? s.mobileNo : school.contactPhone}',
                                                      'अभिभावक: ${s.fatherName} | मो.: ${s.mobileNo.isNotEmpty ? s.mobileNo : school.contactPhone}',
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontSize: 9.5),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      color: Colors.amber.shade100,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              _tr(
                                                lang,
                                                'शैक्षणिक वर्ष: ${state.currentYear.yearName}',
                                                'Year: ${state.currentYear.yearName}',
                                                'शैक्षणिक वर्ष: ${state.currentYear.yearName}',
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.brown),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              _tr(
                                                lang,
                                                'मुख्याध्यापक: ${school.headmasterName}',
                                                'Headmaster: ${school.headmasterName}',
                                                'प्रधानाध्यापक: ${school.headmasterName}',
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.brown),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _printAllIdCards(
    AppStateProvider state,
    List<StudentModel> students,
    int headerStd,
  ) async {
    try {
      final theme = await PdfHelper.buildTheme();
      final pdf = pw.Document(theme: theme);
      final school = state.school;
      final yearName = state.currentYear.yearName;

      for (int i = 0; i < students.length; i += 8) {
        final chunk = students.sublist(i, (i + 8).clamp(0, students.length));
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(24),
            build: (pw.Context ctx) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Center(
                    child: pw.Text(
                      'विद्यार्थी ओळखपत्रे - ${school.schoolName} (इयत्ता $headerStd वी)',
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.SizedBox(height: 12),
                  pw.Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: chunk.map((s) {
                      return pw.Container(
                        width: 250,
                        height: 155,
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: PdfColors.blue900, width: 1.5),
                          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                        ),
                        child: pw.Column(
                          children: [
                            pw.Container(
                              padding: const pw.EdgeInsets.all(4),
                              color: PdfColors.blue900,
                              child: pw.Center(
                                child: pw.Column(
                                  children: [
                                    pw.Text(
                                      school.schoolName,
                                      maxLines: 1,
                                      style: pw.TextStyle(color: PdfColors.white, fontSize: 8.5, fontWeight: pw.FontWeight.bold),
                                    ),
                                    pw.Text(
                                      'U-DISE: ${school.udiseCode} | ${school.blockTaluka}',
                                      style: const pw.TextStyle(color: PdfColors.white, fontSize: 6.5),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(6),
                              child: pw.Row(
                                children: [
                                  pw.Container(
                                    width: 50,
                                    height: 60,
                                    decoration: pw.BoxDecoration(
                                      border: pw.Border.all(color: PdfColors.grey),
                                      color: PdfColors.grey100,
                                    ),
                                    child: pw.Center(
                                      child: pw.Text('PHOTO', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
                                    ),
                                  ),
                                  pw.SizedBox(width: 8),
                                  pw.Expanded(
                                    child: pw.Column(
                                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Text(s.studentNameMr, maxLines: 1, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
                                        if (s.studentNameEn.trim().isNotEmpty)
                                          pw.Text(s.studentNameEn, maxLines: 1, style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
                                        pw.Text('इयत्ता: ${s.standard} (${s.division}) | हजेरी: ${s.getRollNo(state.selectedSemester)}', style: const pw.TextStyle(fontSize: 7.5)),
                                        pw.Text('जी.आर. क्र.: ${s.grNo}', style: const pw.TextStyle(fontSize: 7.5)),
                                        pw.Text('जन्मदिनांक: ${DateFormat("dd/MM/yyyy").format(s.dateOfBirth)}', style: const pw.TextStyle(fontSize: 7.5)),
                                        pw.Text('मोबाईल: ${s.mobileNo.isNotEmpty ? s.mobileNo : school.contactPhone}', style: const pw.TextStyle(fontSize: 7)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            pw.Spacer(),
                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              color: PdfColors.amber100,
                              child: pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                children: [
                                  pw.Text('वर्ष: $yearName', style: const pw.TextStyle(fontSize: 6.5)),
                                  pw.Text('मुख्याध्यापक स्वाक्षरी', style: pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),
        );
      }

      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
        name: 'Student_ID_Cards_Std_$headerStd.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
