import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/student_model.dart';
import '../../providers/app_state_provider.dart';

class SaralUdiseSyncScreen extends StatefulWidget {
  const SaralUdiseSyncScreen({super.key});

  @override
  State<SaralUdiseSyncScreen> createState() => _SaralUdiseSyncScreenState();
}

class _SaralUdiseSyncScreenState extends State<SaralUdiseSyncScreen> {
  bool _isExporting = false;

  String _csvCell(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  Future<void> _exportSaralCsv(
    BuildContext context,
    AppStateProvider state,
    List<StudentModel> students,
  ) async {
    setState(() => _isExporting = true);
    try {
      final buf = StringBuffer('\uFEFF');
      buf.writeln(
        'GR_No,Standard,Division,Roll_No,Student_Name_EN,Student_Name_MR,Gender,DOB,Saral_ID,PEN_No,APAAR_ID,Aadhaar_No,Caste_Category,Religion,Mother_Name,Mobile_No,Bank_Account,IFSC',
      );
      for (final s in students) {
        buf.writeln([
          _csvCell(s.grNo),
          _csvCell('${s.standard}'),
          _csvCell(s.division),
          _csvCell('${s.getRollNo(state.selectedSemester)}'),
          _csvCell(s.studentNameEn),
          _csvCell(s.studentNameMr),
          _csvCell(s.gender),
          _csvCell(DateFormat('dd-MM-yyyy').format(s.dateOfBirth)),
          _csvCell(s.saralId),
          _csvCell(s.penNo),
          _csvCell(s.apaarId),
          _csvCell(s.aadhaarNo),
          _csvCell(s.casteCategory),
          _csvCell(s.religion),
          _csvCell(s.motherName),
          _csvCell(s.mobileNo),
          _csvCell(s.bankAccNo),
          _csvCell(s.ifscCode),
        ].join(','));
      }

      final tempDir = Directory.systemTemp;
      final file = File(
        '${tempDir.path}${Platform.pathSeparator}SARAL_Export_${state.currentYear.yearName}.csv',
      );
      await file.writeAsString(buf.toString(), encoding: utf8);
      if (Platform.isWindows) {
        await Process.run('cmd', ['/c', 'start', '', file.path]);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'सरळ पोर्टल फॉरमॅटनुसार ${students.length} विद्यार्थ्यांचा डेटा एक्सपोर्ट केला: ${file.path}',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('एक्सपोर्ट त्रुटी: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    if (state.currentUser?.isStudent == true || state.currentUser?.isPeon == true) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('सरळ व U-DISE+ डेटा सिंक'),
          backgroundColor: Colors.white,
          elevation: 1,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 52, color: Colors.redAccent),
                SizedBox(height: 12),
                Text(
                  'या खात्यासाठी सरळ (SARAL) व U-DISE+ सिंक सुविधा उपलब्ध नाही.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isMobile = MediaQuery.sizeOf(context).width < 760;
    final school = state.school;
    final students = state
        .getCurrentYearStudents(scoped: true)
        .where((s) => !s.isLeftSchool)
        .toList();

    final boysCount = students.where((s) => s.gender == 'M').length;
    final girlsCount = students.where((s) => s.gender == 'F').length;
    final cwsnCount = students
        .where((s) => s.remarks.contains('दिव्यांग') || s.remarks.toUpperCase().contains('CWSN'))
        .length;
    final stds = state.availableStandards;
    final stdRangeText = stds.isEmpty ? '-' : 'इ. ${stds.first} ते ${stds.last}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.cloud_sync, color: Colors.blueAccent, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'सरळ (SARAL Student Portal) व U-DISE+ डेटा सिंक',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: isMobile ? 14.5 : 18),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.sync_alt, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'महाराष्ट्र शासन - सरळ (SARAL) व भारत सरकार U-DISE+ डेटा इंटिग्रेशन',
                          style: TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'शाळा: ${school.schoolName} | यु-डायस कोड: ${school.udiseCode} | सक्रिय पटसंख्या (${state.currentYear.yearName}): ${students.length} विद्यार्थी',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Two Action Cards
            LayoutBuilder(
              builder: (context, constraints) {
                final stack = constraints.maxWidth < 760;
                final exportCard = Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.file_download, color: Colors.green, size: 22),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text('सरळ (SARAL) एक्सेल एक्सपोर्ट', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'सॉफ्टवेअरमधील सक्रिय विद्यार्थ्यांचा डेटा (Saral ID, PEN, APAAR, आधार, बँक खाते, जात प्रवर्ग, जन्मनोंद) महाराष्ट्र सरळ पोर्टलच्या स्टँडर्ड फॉरमॅटमध्ये तयार करा.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: _isExporting
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.download, size: 18),
                          label: Text(_isExporting ? 'तयार होत आहे...' : 'सरळ CSV डेटा एक्सपोर्ट करा'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          onPressed: _isExporting
                              ? null
                              : () => _exportSaralCsv(context, state, students),
                        ),
                      ],
                    ),
                  ),
                );
                final importCard = Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.upload_file, color: Colors.indigo, size: 22),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text('सरळ एक्सेल डेटा बल्क इंपोर्ट', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'सरळ पोर्टलच्या नमुन्याशी विद्यमान विद्यार्थी डेटा, APAAR व PEN क्रमांक पडताळणी सुरक्षितरीत्या करता येते.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.verified_user, size: 18),
                          label: const Text('डेटा पडताळणी सारांश पहा'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          onPressed: () {
                            final missingPen = students.where((s) => s.penNo.trim().isEmpty).length;
                            final missingApaar = students.where((s) => s.apaarId.trim().isEmpty).length;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'एकूण ${students.length} विद्यार्थी | PEN अपूर्ण: $missingPen | APAAR अपूर्ण: $missingApaar',
                                ),
                                backgroundColor: Colors.blueGrey.shade800,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
                if (stack) {
                  return Column(
                    children: [
                      exportCard,
                      const SizedBox(height: 12),
                      importCard,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: exportCard),
                    const SizedBox(width: 16),
                    Expanded(child: importCard),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // U-DISE+ DCF Summary Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.dashboard_customize, color: AppColors.primary),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'U-DISE+ शालेय माहिती व भौतिक सुविधा गोषवारा (DCF Profile)',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildUdiseStat('एकूण पटसंख्या', '${students.length}', Colors.blue),
                        _buildUdiseStat('मुले (Boys)', '$boysCount', Colors.teal),
                        _buildUdiseStat('मुली (Girls)', '$girlsCount', Colors.purple),
                        _buildUdiseStat('दिव्यांग (CWSN)', '$cwsnCount', Colors.orange),
                        _buildUdiseStat('सक्रिय वर्ग', stdRangeText, Colors.indigo),
                        _buildUdiseStat('माध्यम', school.medium, Colors.brown),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUdiseStat(String title, String val, Color color) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(val, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
