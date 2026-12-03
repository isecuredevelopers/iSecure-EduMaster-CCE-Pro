import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/pdf_helper.dart';
import '../../data/models/attendance_model.dart';
import '../../data/models/student_model.dart';
import '../../data/models/working_days_model.dart';
import '../../providers/app_state_provider.dart';

class MonthlyAttendanceAbstractScreen extends StatefulWidget {
  const MonthlyAttendanceAbstractScreen({super.key});

  @override
  State<MonthlyAttendanceAbstractScreen> createState() =>
      _MonthlyAttendanceAbstractScreenState();
}

class _MonthlyAttendanceAbstractScreenState
    extends State<MonthlyAttendanceAbstractScreen> {
  int _selectedMonthIndex = 5; // ऑक्टोबर (1 = जून .. 11 = एप्रिल)
  late int _workingDays;
  late final TextEditingController _wdCtrl;
  bool _initialized = false;

  final List<String> _months = [
    'जून',
    'जुलै',
    'ऑगस्ट',
    'सप्टेंबर',
    'ऑक्टोबर',
    'नोव्हेंबर',
    'डिसेंबर',
    'जानेवारी',
    'फेब्रुवारी',
    'मार्च',
    'एप्रिल',
  ];

  final List<({String code, String label})> _categories = const [
    (code: 'SC', label: 'SC (अनुसूचित जाती)'),
    (code: 'ST', label: 'ST (अनुसूचित जमाती)'),
    (code: 'VJNT', label: 'VJNT (विमुक्त जाती / भटक्या जमाती)'),
    (code: 'OBC', label: 'OBC (इतर मागास वर्ग)'),
    (code: 'SBC', label: 'SBC (विशेष मागास प्रवर्ग)'),
    (code: 'SEBC', label: 'SEBC (सामाजिक व शैक्षणिकदृष्ट्या मागास)'),
    (code: 'EWS', label: 'EWS (आर्थिकदृष्ट्या दुर्बल घटक)'),
    (code: 'OPEN', label: 'OPEN (खुला प्रवर्ग)'),
  ];

  @override
  void initState() {
    super.initState();
    _workingDays = 22;
    _wdCtrl = TextEditingController(text: '$_workingDays');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = context.read<AppStateProvider>();
      _workingDays = _getWorkingDaysForMonth(state.workingDays, _selectedMonthIndex);
      _wdCtrl.text = '$_workingDays';
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _wdCtrl.dispose();
    super.dispose();
  }

  int _getWorkingDaysForMonth(WorkingDaysModel wd, int monthIdx) {
    switch (monthIdx) {
      case 1: return wd.jun;
      case 2: return wd.jul;
      case 3: return wd.aug;
      case 4: return wd.sep;
      case 5: return wd.oct;
      case 6: return wd.nov;
      case 7: return wd.dec;
      case 8: return wd.jan;
      case 9: return wd.feb;
      case 10: return wd.mar;
      case 11: return wd.apr;
      default: return wd.oct;
    }
  }

  int _getStudentMonthDays(AttendanceModel? att, int monthIdx) {
    if (att == null) return 0;
    switch (monthIdx) {
      case 1: return att.jun;
      case 2: return att.jul;
      case 3: return att.aug;
      case 4: return att.sep;
      case 5: return att.oct;
      case 6: return att.nov;
      case 7: return att.dec;
      case 8: return att.jan;
      case 9: return att.feb;
      case 10: return att.mar;
      case 11: return att.apr;
      default: return 0;
    }
  }

  ({
    int boys,
    int bDays,
    int girls,
    int gDays,
    int totalRoll,
    int totalDays,
    double avgAtt,
    double pct,
  }) _calcCategoryStats(
    AppStateProvider state,
    List<StudentModel> categoryStudents,
  ) {
    final boyList = categoryStudents.where((s) => s.gender == 'M').toList();
    final girlList = categoryStudents.where((s) => s.gender == 'F').toList();
    int bDays = 0;
    for (final s in boyList) {
      bDays += _getStudentMonthDays(state.findAttendance(s.id), _selectedMonthIndex);
    }
    int gDays = 0;
    for (final s in girlList) {
      gDays += _getStudentMonthDays(state.findAttendance(s.id), _selectedMonthIndex);
    }
    // Include any 'T' (other) gender students cleanly in totalDays/totalRoll
    int otherDays = 0;
    final otherList = categoryStudents.where((s) => s.gender != 'M' && s.gender != 'F').toList();
    for (final s in otherList) {
      otherDays += _getStudentMonthDays(state.findAttendance(s.id), _selectedMonthIndex);
    }
    final totalRoll = categoryStudents.length;
    final totalDays = bDays + gDays + otherDays;
    final avgAtt = _workingDays > 0 ? totalDays / _workingDays : 0.0;
    final maxPossible = totalRoll * _workingDays;
    final pct = maxPossible > 0 ? (totalDays / maxPossible) * 100 : 0.0;
    return (
      boys: boyList.length,
      bDays: bDays,
      girls: girlList.length,
      gDays: gDays,
      totalRoll: totalRoll,
      totalDays: totalDays,
      avgAtt: avgAtt,
      pct: pct,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final currentUser = state.currentUser;
    final isBlocked = (currentUser?.isStudent ?? false) || (currentUser?.isPeon ?? false);
    final isMobile = MediaQuery.of(context).size.width < 700;

    if (isBlocked) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('मासिक उपस्थिती गोषवारा')),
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

    final school = state.school;
    final students = state.getCurrentYearStudents(scoped: true);
    final knownCodes = _categories.map((c) => c.code).toSet();
    final otherStudents = students.where((s) => !knownCodes.contains(s.casteCategory)).toList();
    final grandStats = _calcCategoryStats(state, students);
    final stdSummary = state.availableStandards.isEmpty
        ? '-'
        : state.availableStandards.length == 1
            ? 'इयत्ता ${state.availableStandards.first} वी'
            : 'इयत्ता ${state.availableStandards.first} ते ${state.availableStandards.last} वी';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.assessment, color: Colors.blueAccent, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'मासिक उपस्थिती गोषवारा (Monthly Attendance Abstract - Form A/B)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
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
            // Filter Bar
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Icon(Icons.calendar_month, color: AppColors.primary),
                          const Text('माहे निवडा: ', style: TextStyle(fontWeight: FontWeight.bold)),
                          DropdownButton<int>(
                            value: _selectedMonthIndex,
                            items: _months
                                .asMap()
                                .entries
                                .map((e) => DropdownMenuItem(value: e.key + 1, child: Text(e.value)))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                final defaultDays = _getWorkingDaysForMonth(state.workingDays, val);
                                setState(() {
                                  _selectedMonthIndex = val;
                                  _workingDays = defaultDays;
                                  _wdCtrl.text = '$defaultDays';
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          const Text('शासकीय कामकाजाचे दिवस: ', style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(
                            width: 70,
                            child: TextField(
                              controller: _wdCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                isDense: true,
                              ),
                              onChanged: (val) {
                                final parsed = int.tryParse(val.trim());
                                if (parsed != null && parsed >= 0 && parsed <= 31) {
                                  setState(() => _workingDays = parsed);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.print, size: 18),
                        label: const Text('अधिकृत गोषवारा प्रिंट करा'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        onPressed: () => _printAttendanceAbstract(state, students, otherStudents, grandStats),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Official Form A/B Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 12 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            'जिल्हा परिषद शिक्षण विभाग - मासिक उपस्थिती गोषवारा (Form A & B)',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'शाळा: ${school.schoolName} | केंद्र: ${school.cluster} | ता.: ${school.blockTaluka} | जि.: ${school.district}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                          ),
                          Text(
                            'माहे: ${_months[(_selectedMonthIndex - 1).clamp(0, 10)]} | कामकाजाचे दिवस: $_workingDays दिवस | $stdSummary',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 24),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
                        border: TableBorder.all(color: Colors.grey.shade300),
                        columns: const [
                          DataColumn(label: Text('अ.क्र.', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('जात / सामाजिक प्रवर्ग', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('मुले (पट)', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('मुले (हजर दिवस)', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('मुली (पट)', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('मुली (हजर दिवस)', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('एकूण पटसंख्या', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('एकूण हजेरी दिवस', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('सरासरी उपस्थिती', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('शेकडा प्रमाण (%)', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: [
                          ..._categories.asMap().entries.map((entry) {
                            final idx = entry.key + 1;
                            final cat = entry.value;
                            final catStudents = students.where((s) => s.casteCategory == cat.code).toList();
                            final stats = _calcCategoryStats(state, catStudents);

                            return DataRow(
                              cells: [
                                DataCell(Text('$idx')),
                                DataCell(Text(cat.label, style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(Text('${stats.boys}')),
                                DataCell(Text('${stats.bDays}')),
                                DataCell(Text('${stats.girls}')),
                                DataCell(Text('${stats.gDays}')),
                                DataCell(Text('${stats.totalRoll}', style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataCell(Text('${stats.totalDays}')),
                                DataCell(Text(stats.avgAtt.toStringAsFixed(1))),
                                DataCell(
                                  Text(
                                    '${stats.pct.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: stats.pct >= 75 ? Colors.green.shade800 : Colors.orange.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                          if (otherStudents.isNotEmpty)
                            (() {
                              final stats = _calcCategoryStats(state, otherStudents);
                              return DataRow(
                                cells: [
                                  DataCell(Text('${_categories.length + 1}')),
                                  const DataCell(Text('इतर (Other)', style: TextStyle(fontWeight: FontWeight.w600))),
                                  DataCell(Text('${stats.boys}')),
                                  DataCell(Text('${stats.bDays}')),
                                  DataCell(Text('${stats.girls}')),
                                  DataCell(Text('${stats.gDays}')),
                                  DataCell(Text('${stats.totalRoll}', style: const TextStyle(fontWeight: FontWeight.bold))),
                                  DataCell(Text('${stats.totalDays}')),
                                  DataCell(Text(stats.avgAtt.toStringAsFixed(1))),
                                  DataCell(Text('${stats.pct.toStringAsFixed(1)}%')),
                                ],
                              );
                            })(),
                          DataRow(
                            color: WidgetStateProperty.all(Colors.grey.shade200),
                            cells: [
                              const DataCell(Text('')),
                              const DataCell(Text('एकूण सर्व प्रवर्ग (Grand Total)',
                                  style: TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text('${grandStats.boys}', style: const TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text('${grandStats.bDays}', style: const TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text('${grandStats.girls}', style: const TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text('${grandStats.gDays}', style: const TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text('${grandStats.totalRoll}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                              DataCell(Text('${grandStats.totalDays}', style: const TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text(grandStats.avgAtt.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(
                                Text(
                                  '${grandStats.pct.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: grandStats.pct >= 75 ? Colors.green : Colors.orange.shade800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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

  Future<void> _printAttendanceAbstract(
    AppStateProvider state,
    List<StudentModel> students,
    List<StudentModel> otherStudents,
    ({
      int boys,
      int bDays,
      int girls,
      int gDays,
      int totalRoll,
      int totalDays,
      double avgAtt,
      double pct,
    }) grandStats,
  ) async {
    try {
      final theme = await PdfHelper.buildTheme();
      final pdf = pw.Document(theme: theme);
      final school = state.school;
      final monthName = _months[(_selectedMonthIndex - 1).clamp(0, 10)];

      final rows = <List<String>>[
        ..._categories.asMap().entries.map((entry) {
          final cat = entry.value;
          final stats = _calcCategoryStats(
            state,
            students.where((s) => s.casteCategory == cat.code).toList(),
          );
          return [
            '${entry.key + 1}',
            cat.label,
            '${stats.boys}',
            '${stats.bDays}',
            '${stats.girls}',
            '${stats.gDays}',
            '${stats.totalRoll}',
            '${stats.totalDays}',
            stats.avgAtt.toStringAsFixed(1),
            '${stats.pct.toStringAsFixed(1)}%',
          ];
        }),
        if (otherStudents.isNotEmpty)
          () {
            final stats = _calcCategoryStats(state, otherStudents);
            return [
              '${_categories.length + 1}',
              'इतर (Other)',
              '${stats.boys}',
              '${stats.bDays}',
              '${stats.girls}',
              '${stats.gDays}',
              '${stats.totalRoll}',
              '${stats.totalDays}',
              stats.avgAtt.toStringAsFixed(1),
              '${stats.pct.toStringAsFixed(1)}%',
            ];
          }(),
        [
          '-',
          'एकूण सर्व प्रवर्ग (Grand Total)',
          '${grandStats.boys}',
          '${grandStats.bDays}',
          '${grandStats.girls}',
          '${grandStats.gDays}',
          '${grandStats.totalRoll}',
          '${grandStats.totalDays}',
          grandStats.avgAtt.toStringAsFixed(1),
          '${grandStats.pct.toStringAsFixed(1)}%',
        ],
      ];

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.all(28),
          build: (pw.Context ctx) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text('जिल्हा परिषद शिक्षण विभाग, जिल्हा: ${school.district}',
                          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.Text('मासिक उपस्थिती गोषवारा पत्रक (Form A / B)',
                          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                      pw.Text('${school.schoolName} | केंद्र: ${school.cluster} | तालुका: ${school.blockTaluka} | U-DISE: ${school.udiseCode}',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('माहे: $monthName | कामकाजाचे दिवस: $_workingDays दिवस | शैक्षणिक वर्ष: ${state.currentYear.yearName}',
                          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                      pw.Divider(thickness: 1),
                    ],
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.TableHelper.fromTextArray(
                  headerStyle: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
                  cellStyle: const pw.TextStyle(fontSize: 8),
                  headers: ['अ.क्र.', 'सामाजिक प्रवर्ग', 'मुले (पट)', 'मुले (हजर)', 'मुली (पट)', 'मुली (हजर)', 'एकूण पट', 'एकूण हजेरी', 'सरासरी', '%'],
                  data: rows,
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('तयार करणार (लिपिक/शिक्षक)', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text('केंद्रप्रमुख स्वाक्षरी', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text('मुख्याध्यापक स्वाक्षरी व शिक्का', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ],
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
        name: 'Monthly_Attendance_Abstract_$monthName.pdf',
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
