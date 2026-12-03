import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/constants/app_colors.dart';
import '../../core/services/pdf_helper.dart';
import '../../data/models/student_model.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/school_logo_widget.dart';

class BonafideCertificateScreen extends StatefulWidget {
  const BonafideCertificateScreen({super.key});

  @override
  State<BonafideCertificateScreen> createState() => _BonafideCertificateScreenState();
}

class _BonafideCertificateScreenState extends State<BonafideCertificateScreen> {
  String? _selectedStudentId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final currentUser = state.currentUser;
    final isBlocked = (currentUser?.isStudent ?? false) || (currentUser?.isPeon ?? false);
    final isMobile = MediaQuery.of(context).size.width < 800;

    if (isBlocked) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('बोनाफाईड प्रमाणपत्र (Bonafide Certificate)')),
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
    final school = state.school;
    final StudentModel? student = students.isEmpty
        ? null
        : students.firstWhere(
            (s) => s.id == _selectedStudentId,
            orElse: () => students.first,
          );
    if (student != null && _selectedStudentId != student.id) {
      _selectedStudentId = student.id;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'बोनाफाईड प्रमाणपत्र (Bonafide Certificate)',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (student != null)
            Padding(
              padding: EdgeInsets.only(right: isMobile ? 10 : 20),
              child: ElevatedButton.icon(
                onPressed: () => _printBonafide(context, state, student),
                icon: const Icon(Icons.print, size: 18),
                label: Text(isMobile ? 'PDF' : 'प्रमाणपत्र प्रिंट करा (Print Certificate)'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            )
        ],
      ),
      body: students.isEmpty || student == null
          ? const Center(child: Text('विद्यार्थी आढळले नाहीत.'))
          : LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 800;
                final isGirl = student.gender == 'F';
                final placeText = school.blockTaluka.trim().isNotEmpty
                    ? school.blockTaluka.trim()
                    : (school.address.trim().isNotEmpty ? school.address.trim() : '-');

                final certificate = SingleChildScrollView(
                  padding: EdgeInsets.all(narrow ? 12 : 24),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 680),
                      padding: EdgeInsets.all(narrow ? 18 : 36),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD97706), width: 3),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SchoolLogoWidget(
                            logoUrl: school.logoUrl,
                            size: narrow ? 46 : 56,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          const SizedBox(height: 8),
                          if (school.sansthaName.trim().isNotEmpty)
                            Text(
                              school.sansthaName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            school.schoolName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: narrow ? 18 : 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            '${school.address} • U-DISE: ${school.udiseCode}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFD97706)),
                            ),
                            child: const Text(
                              'बोनाफाईड प्रमाणपत्र (BONAFIDE CERTIFICATE)',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF92400E)),
                            ),
                          ),
                          const SizedBox(height: 22),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: RichText(
                              textAlign: TextAlign.justify,
                              text: TextSpan(
                                style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.9),
                                children: [
                                  TextSpan(text: 'दाखला देण्यात येतो की, ${isGirl ? "कुमारी" : "कुमार"} '),
                                  TextSpan(text: student.studentNameMr, style: const TextStyle(fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                                  TextSpan(text: ' ${isGirl ? "ही" : "हा"} आमच्या शाळे${isGirl ? "ची" : "चा"} सन '),
                                  TextSpan(text: state.currentYear.yearName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const TextSpan(text: ' या शैक्षणिक वर्षात इयत्ता '),
                                  TextSpan(text: '${student.standard} तुकडी ${student.division}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  TextSpan(text: ' मध्ये नियमित शिकत असलेल${isGirl ? "ी विद्यार्थिनी" : "ा विद्यार्थी"} आहे.\n'),
                                  TextSpan(text: 'शाळेच्या जनरल रजिस्टर (GR No.) प्रमाणे ${isGirl ? "तिचा" : "त्याचा"} दाखल क्रमांक '),
                                  TextSpan(text: student.grNo, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const TextSpan(text: ' असा असून जन्मदिनांक '),
                                  TextSpan(text: DateFormat('dd/MM/yyyy').format(student.dateOfBirth), style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const TextSpan(text: ' आहे. तसेच जात प्रवर्ग '),
                                  TextSpan(text: student.casteCategory, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const TextSpan(text: ' आहे.\nसदर प्रमाणपत्र विद्यार्थ्याच्या विनंतीवरून शैक्षणिक कारणास्तव देण्यात येत आहे.'),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),

                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            runSpacing: 20,
                            spacing: 24,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('दिनांक: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  Text('स्थळ: $placeText', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                              Column(
                                children: [
                                  Container(width: 140, height: 1, color: Colors.black45),
                                  const SizedBox(height: 6),
                                  Text(
                                    'मुख्याध्यापक स्वाक्षरी व शिक्का\n${school.schoolName}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );

                if (narrow) {
                  return Column(
                    children: [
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
                              child: Text('${stu.studentNameMr} (GR: ${stu.grNo})', overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedStudentId = val);
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(child: certificate),
                    ],
                  );
                }

                return Row(
                  children: [
                    Container(
                      width: 280,
                      color: Colors.white,
                      child: ListView.separated(
                        itemCount: students.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, idx) {
                          final stu = students[idx];
                          final isSelected = stu.id == student.id;
                          return ListTile(
                            selected: isSelected,
                            selectedTileColor: AppColors.primary.withOpacity(0.08),
                            title: Text(stu.studentNameMr, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                            subtitle: Text('GR: ${stu.grNo}', style: const TextStyle(fontSize: 11)),
                            onTap: () => setState(() => _selectedStudentId = stu.id),
                          );
                        },
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: certificate),
                  ],
                );
              },
            ),
    );
  }

  Future<void> _printBonafide(BuildContext context, AppStateProvider state, StudentModel student) async {
    try {
      final theme = await PdfHelper.buildTheme();
      final pdf = pw.Document(theme: theme);
      final isGirl = student.gender == 'F';
      final placeText = state.school.blockTaluka.trim().isNotEmpty
          ? state.school.blockTaluka.trim()
          : state.school.address.trim();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context ctx) {
            return pw.Container(
              padding: const pw.EdgeInsets.all(24),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.amber800, width: 2),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  if (state.school.sansthaName.trim().isNotEmpty)
                    pw.Center(child: pw.Text(state.school.sansthaName, style: const pw.TextStyle(fontSize: 12))),
                  pw.Center(
                    child: pw.Text(state.school.schoolName, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Center(
                    child: pw.Text('${state.school.address} • U-DISE: ${state.school.udiseCode}', style: const pw.TextStyle(fontSize: 10)),
                  ),
                  pw.SizedBox(height: 18),
                  pw.Center(
                    child: pw.Text('बोनाफाईड प्रमाणपत्र (BONAFIDE CERTIFICATE)', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.SizedBox(height: 24),
                  pw.Text(
                    'दाखला देण्यात येतो की, ${isGirl ? "कुमारी" : "कुमार"} ${student.studentNameMr} ${isGirl ? "ही" : "हा"} आमच्या शाळे${isGirl ? "ची" : "चा"} सन ${state.currentYear.yearName} या शैक्षणिक वर्षात इयत्ता ${student.standard} (तुकडी ${student.division}) मध्ये नियमित शिकत असलेल${isGirl ? "ी विद्यार्थिनी" : "ा विद्यार्थी"} आहे.',
                    style: const pw.TextStyle(fontSize: 12, lineSpacing: 6),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    'जनरल रजिस्टर क्र. (GR No.): ${student.grNo} | जन्मदिनांक: ${DateFormat('dd/MM/yyyy').format(student.dateOfBirth)} | प्रवर्ग: ${student.casteCategory}',
                    style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text('सदर प्रमाणपत्र विद्यार्थ्याच्या विनंतीवरून शैक्षणिक कारणास्तव देण्यात येत आहे.', style: const pw.TextStyle(fontSize: 11.5)),
                  pw.SizedBox(height: 60),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('दिनांक: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 10.5)),
                          pw.Text('स्थळ: $placeText', style: const pw.TextStyle(fontSize: 10.5)),
                        ],
                      ),
                      pw.Text('मुख्याध्यापक स्वाक्षरी व शिक्का', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'Bonafide_${student.grNo}.pdf',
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
