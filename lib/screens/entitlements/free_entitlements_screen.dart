import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/pdf_helper.dart';
import '../../data/models/free_entitlements_model.dart';
import '../../data/models/student_model.dart';
import '../../providers/app_state_provider.dart';

class FreeEntitlementsScreen extends StatefulWidget {
  const FreeEntitlementsScreen({super.key});

  @override
  State<FreeEntitlementsScreen> createState() => _FreeEntitlementsScreenState();
}

class _FreeEntitlementsScreenState extends State<FreeEntitlementsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _isUniformEligible(StudentModel stu) {
    final isGirl = stu.gender == 'F';
    return isGirl ||
        stu.casteCategory == 'SC' ||
        stu.casteCategory == 'ST' ||
        stu.casteCategory == 'VJNT';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final currentUser = state.currentUser;
    final isBlocked = (currentUser?.isStudent ?? false) || (currentUser?.isPeon ?? false);
    final isMobile = MediaQuery.of(context).size.width < 680;

    if (isBlocked) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('समग्र शिक्षा - मोफत पाठ्यपुस्तके व गणवेश')),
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_stories, color: Colors.indigo, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'समग्र शिक्षा - मोफत पाठ्यपुस्तके व गणवेश वाटप नोंदवही',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: isMobile,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.menu_book), text: 'मोफत पाठ्यपुस्तक वाटप नोंदवही'),
            Tab(icon: Icon(Icons.checkroom), text: 'मोफत गणवेश वाटप नोंदवही'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTextbooksTab(context, state, isMobile),
          _buildUniformsTab(context, state, isMobile),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 1: मोफत पाठ्यपुस्तक वाटप नोंदवही
  // ==========================================
  Widget _buildTextbooksTab(BuildContext context, AppStateProvider state, bool isMobile) {
    final currentStudents = state.filteredStudents;
    final canEdit = state.canEditStudentRecord(state.selectedStd, state.selectedDiv);

    return Padding(
      padding: EdgeInsets.all(isMobile ? 10 : 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.book, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'इयत्ता ${state.selectedStd} वी (${state.selectedDiv}) - मोफत पाठ्यपुस्तक नोंदवही',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (canEdit && currentStudents.isNotEmpty)
                          ElevatedButton.icon(
                            icon: const Icon(Icons.done_all, size: 16),
                            label: const Text('सर्वांना वाटप नोंद'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () async {
                              for (final s in currentStudents) {
                                final rec = TextbookDistributionRecord(
                                  id: 'tb_${s.id}',
                                  studentId: s.id,
                                  studentName: s.studentNameMr,
                                  standard: s.standard,
                                  division: s.division,
                                  grNo: s.grNo,
                                  setsReceivedCount: 1,
                                  distributionDate: DateTime.now(),
                                  isDistributed: true,
                                  hasSignature: true,
                                  remark: 'सर्व विषयांचे संच मिळाले',
                                );
                                await state.saveTextbookDistribution(rec);
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('इयत्तेतील सर्व विद्यार्थ्यांची वाटप नोंद अद्ययावत केली!')),
                                );
                              }
                            },
                          ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.print, size: 16),
                          label: const Text('प्रिंट करा'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: currentStudents.isEmpty ? null : () => _printTextbookRegister(state, currentStudents),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 20),
              Expanded(
                child: currentStudents.isEmpty
                    ? const Center(child: Text('या वर्गात अद्याप विद्यार्थी नाहीत.'))
                    : ListView.separated(
                        itemCount: currentStudents.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final stu = currentStudents[index];
                          final rec = state.textbookDistributions.firstWhere(
                            (t) => t.studentId == stu.id,
                            orElse: () => TextbookDistributionRecord(
                              id: 'tb_${stu.id}',
                              studentId: stu.id,
                              studentName: stu.studentNameMr,
                              standard: stu.standard,
                              division: stu.division,
                              grNo: stu.grNo,
                              setsReceivedCount: 0,
                              distributionDate: DateTime.now(),
                              isDistributed: false,
                              hasSignature: false,
                              remark: '',
                            ),
                          );

                          final trailingControls = Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Chip(
                                label: Text(
                                  rec.isDistributed ? 'वाटप पूर्ण ✓' : 'शिल्लक',
                                  style: TextStyle(
                                    color: rec.isDistributed ? Colors.green.shade900 : Colors.red.shade900,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: rec.isDistributed ? Colors.green.shade100 : Colors.red.shade100,
                              ),
                              if (canEdit)
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blueGrey, size: 20),
                                  tooltip: 'तपशील बदला',
                                  onPressed: () => _showEditTextbookDialog(context, state, stu, rec),
                                ),
                            ],
                          );

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade50,
                              child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            title: Text(
                              stu.studentNameMr,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'हजेरी क्र.: ${stu.getRollNo(state.selectedSemester)} | जी.आर. क्र.: ${stu.grNo} | संच: ${rec.setsReceivedCount} | वाटप दिनांक: ${DateFormat('dd-MM-yyyy').format(rec.distributionDate)}',
                                ),
                                if (isMobile) ...[const SizedBox(height: 6), trailingControls],
                              ],
                            ),
                            trailing: isMobile ? null : trailingControls,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditTextbookDialog(
      BuildContext context, AppStateProvider state, StudentModel stu, TextbookDistributionRecord rec) {
    bool isDist = rec.isDistributed;
    final remarkCtrl = TextEditingController(text: rec.remark);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('${stu.studentNameMr} - पाठ्यपुस्तक नोंद'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheckboxListTile(
                title: const Text('पाठ्यपुस्तके संच प्राप्त झाला का?'),
                value: isDist,
                onChanged: (val) => setDialogState(() => isDist = val ?? false),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: remarkCtrl,
                decoration: const InputDecoration(labelText: 'शेरा', border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('रद्द करा')),
            ElevatedButton(
              onPressed: () async {
                final updated = TextbookDistributionRecord(
                  id: rec.id,
                  studentId: stu.id,
                  studentName: stu.studentNameMr,
                  standard: stu.standard,
                  division: stu.division,
                  grNo: stu.grNo,
                  setsReceivedCount: isDist ? 1 : 0,
                  distributionDate: DateTime.now(),
                  isDistributed: isDist,
                  hasSignature: isDist,
                  remark: remarkCtrl.text.trim(),
                );
                await state.saveTextbookDistribution(updated);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('जतन करा'),
            ),
          ],
        ),
      ),
    ).whenComplete(remarkCtrl.dispose);
  }

  // ==========================================
  // TAB 2: मोफत गणवेश वाटप नोंदवही
  // ==========================================
  Widget _buildUniformsTab(BuildContext context, AppStateProvider state, bool isMobile) {
    final currentStudents = state.filteredStudents;
    final canEdit = state.canEditStudentRecord(state.selectedStd, state.selectedDiv);

    return Padding(
      padding: EdgeInsets.all(isMobile ? 10 : 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.checkroom, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'इयत्ता ${state.selectedStd} वी (${state.selectedDiv}) - मोफत गणवेश नोंदवही (२ जोडी)',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (canEdit && currentStudents.isNotEmpty)
                          ElevatedButton.icon(
                            icon: const Icon(Icons.done_all, size: 16),
                            label: const Text('पात्रांना वाटप नोंद'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () async {
                              final now = DateTime.now();
                              for (final s in currentStudents) {
                                final isElig = _isUniformEligible(s);
                                final rec = UniformDistributionRecord(
                                  id: 'uni_${s.id}',
                                  studentId: s.id,
                                  studentName: s.studentNameMr,
                                  standard: s.standard,
                                  division: s.division,
                                  grNo: s.grNo,
                                  gender: s.gender,
                                  category: s.casteCategory,
                                  isEligible: isElig,
                                  set1Given: isElig,
                                  set2Given: isElig,
                                  set1Date: isElig ? now : null,
                                  set2Date: isElig ? now : null,
                                  mode: 'थेट गणवेश वाटप',
                                  remark: isElig ? '२ जोडी गणवेश वाटप पूर्ण' : 'नियमित शुल्क पात्र नाही',
                                );
                                await state.saveUniformDistribution(rec);
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('पात्र विद्यार्थ्यांची गणवेश वाटप नोंद जतन केली!')),
                                );
                              }
                            },
                          ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.print, size: 16),
                          label: const Text('गणवेश रजिस्टर प्रिंट'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: currentStudents.isEmpty ? null : () => _printUniformRegister(state, currentStudents),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 20),
              Expanded(
                child: currentStudents.isEmpty
                    ? const Center(child: Text('या वर्गात अद्याप विद्यार्थी नाहीत.'))
                    : ListView.separated(
                        itemCount: currentStudents.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final stu = currentStudents[index];
                          final isEligible = _isUniformEligible(stu);

                          final rec = state.uniformDistributions.firstWhere(
                            (u) => u.studentId == stu.id,
                            orElse: () => UniformDistributionRecord(
                              id: 'uni_${stu.id}',
                              studentId: stu.id,
                              studentName: stu.studentNameMr,
                              standard: stu.standard,
                              division: stu.division,
                              grNo: stu.grNo,
                              gender: stu.gender,
                              category: stu.casteCategory,
                              isEligible: isEligible,
                              set1Given: false,
                              set2Given: false,
                              mode: 'थेट गणवेश वाटप',
                              remark: '',
                            ),
                          );

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.purple.shade50,
                              child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            title: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(stu.studentNameMr, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text('${stu.genderTextMr} | ${stu.casteCategory}', style: const TextStyle(fontSize: 10)),
                                ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'हजेरी क्र.: ${stu.getRollNo(state.selectedSemester)} | जी.आर.: ${stu.grNo} | जोडी १: ${rec.set1Given ? "वाटप ✓" : "शिल्लक"} | जोडी २: ${rec.set2Given ? "वाटप ✓" : "शिल्लक"} | पद्धत: ${rec.mode}',
                                ),
                                if (isMobile) ...[
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: rec.isEligible ? Colors.teal.shade50 : Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: rec.isEligible ? Colors.teal : Colors.grey),
                                        ),
                                        child: Text(
                                          rec.isEligible ? 'पात्र लाभार्थी' : 'अपात्र',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.bold,
                                            color: rec.isEligible ? Colors.teal.shade900 : Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                      if (canEdit)
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.blueGrey, size: 20),
                                          tooltip: 'गणवेश वाटप अद्यतनित करा',
                                          onPressed: () => _showEditUniformDialog(context, state, stu, rec),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                            trailing: isMobile
                                ? null
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: rec.isEligible ? Colors.teal.shade50 : Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: rec.isEligible ? Colors.teal : Colors.grey),
                                        ),
                                        child: Text(
                                          rec.isEligible ? 'पात्र लाभार्थी' : 'अपात्र',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.bold,
                                            color: rec.isEligible ? Colors.teal.shade900 : Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                      if (canEdit)
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.blueGrey, size: 20),
                                          tooltip: 'गणवेश वाटप अद्यतनित करा',
                                          onPressed: () => _showEditUniformDialog(context, state, stu, rec),
                                        ),
                                    ],
                                  ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditUniformDialog(
    BuildContext context,
    AppStateProvider state,
    StudentModel stu,
    UniformDistributionRecord rec,
  ) {
    bool set1 = rec.set1Given;
    bool set2 = rec.set2Given;
    String mode = rec.mode.isNotEmpty ? rec.mode : 'थेट गणवेश वाटप';
    final remarkCtrl = TextEditingController(text: rec.remark);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('${stu.studentNameMr} - गणवेश वाटप नोंद'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheckboxListTile(
                title: const Text('पहिली गणवेश जोडी वितरित (Set 1)'),
                value: set1,
                onChanged: (v) => setDialogState(() => set1 = v ?? false),
              ),
              CheckboxListTile(
                title: const Text('दुसरी गणवेश जोडी वितरित (Set 2)'),
                value: set2,
                onChanged: (v) => setDialogState(() => set2 = v ?? false),
              ),
              DropdownButtonFormField<String>(
                value: const ['थेट गणवेश वाटप', 'DBT (थेट बँक खाते)'].contains(mode) ? mode : 'थेट गणवेश वाटप',
                decoration: const InputDecoration(labelText: 'वाटप पद्धत'),
                items: const [
                  DropdownMenuItem(value: 'थेट गणवेश वाटप', child: Text('थेट गणवेश वाटप')),
                  DropdownMenuItem(value: 'DBT (थेट बँक खाते)', child: Text('DBT (थेट बँक खाते)')),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => mode = v);
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: remarkCtrl,
                decoration: const InputDecoration(labelText: 'शेरा', border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('रद्द करा')),
            ElevatedButton(
              onPressed: () async {
                final now = DateTime.now();
                final updated = UniformDistributionRecord(
                  id: rec.id,
                  studentId: stu.id,
                  studentName: stu.studentNameMr,
                  standard: stu.standard,
                  division: stu.division,
                  grNo: stu.grNo,
                  gender: stu.gender,
                  category: stu.casteCategory,
                  isEligible: _isUniformEligible(stu),
                  set1Given: set1,
                  set2Given: set2,
                  set1Date: set1 ? (rec.set1Date ?? now) : null,
                  set2Date: set2 ? (rec.set2Date ?? now) : null,
                  mode: mode,
                  remark: remarkCtrl.text.trim(),
                );
                await state.saveUniformDistribution(updated);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('जतन करा'),
            ),
          ],
        ),
      ),
    ).whenComplete(remarkCtrl.dispose);
  }

  Future<void> _printTextbookRegister(
    AppStateProvider state,
    List<StudentModel> currentStudents,
  ) async {
    try {
      final theme = await PdfHelper.buildTheme();
      final pdf = pw.Document(theme: theme);
      final school = state.school;

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(28),
          build: (pw.Context ctx) {
            return [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text('महाराष्ट्र शासन - समग्र शिक्षा अभियान',
                        style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    pw.Text('मोफत पाठ्यपुस्तके वाटप नोंदवही (Free Textbooks Register)',
                        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    pw.Text('${school.schoolName} | U-DISE: ${school.udiseCode}', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text('इयत्ता: ${state.selectedStd} वी, तुकडी: ${state.selectedDiv} | शैक्षणिक वर्ष: ${state.currentYear.yearName}',
                        style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                    pw.Divider(thickness: 1),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                cellStyle: const pw.TextStyle(fontSize: 8.5),
                headers: ['अ.क्र.', 'जी.आर. क्र.', 'विद्यार्थ्याचे पूर्ण नाव', 'प्राप्त संच', 'वाटप दिनांक', 'स्थिती'],
                data: currentStudents.asMap().entries.map((e) {
                  final s = e.value;
                  final rec = state.textbookDistributions.where((t) => t.studentId == s.id).firstOrNull;
                  final dist = rec?.isDistributed ?? false;
                  return [
                    '${e.key + 1}',
                    s.grNo,
                    s.studentNameMr,
                    '${rec?.setsReceivedCount ?? 0}',
                    rec != null && dist ? DateFormat('dd-MM-yyyy').format(rec.distributionDate) : '-',
                    dist ? 'वाटप पूर्ण ✓' : 'शिल्लक',
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 24),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('वर्गशिक्षक स्वाक्षरी', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('मुख्याध्यापक स्वाक्षरी व शिक्का', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                ],
              ),
            ];
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
        name: 'Textbook_Register_Std_${state.selectedStd}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _printUniformRegister(
    AppStateProvider state,
    List<StudentModel> currentStudents,
  ) async {
    try {
      final theme = await PdfHelper.buildTheme();
      final pdf = pw.Document(theme: theme);
      final school = state.school;

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(28),
          build: (pw.Context ctx) {
            return [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text('महाराष्ट्र शासन - समग्र शिक्षा अभियान',
                        style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    pw.Text('मोफत गणवेश वाटप नोंदवही (Free Uniform Register - २ जोडी)',
                        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    pw.Text('${school.schoolName} | U-DISE: ${school.udiseCode}', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text('इयत्ता: ${state.selectedStd} वी, तुकडी: ${state.selectedDiv} | शैक्षणिक वर्ष: ${state.currentYear.yearName}',
                        style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                    pw.Divider(thickness: 1),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                cellStyle: const pw.TextStyle(fontSize: 8.5),
                headers: ['अ.क्र.', 'विद्यार्थ्याचे नाव', 'लिंग / प्रवर्ग', 'पात्रता', 'जोडी १', 'जोडी २', 'पद्धत'],
                data: currentStudents.asMap().entries.map((e) {
                  final s = e.value;
                  final isElig = _isUniformEligible(s);
                  final rec = state.uniformDistributions.where((u) => u.studentId == s.id).firstOrNull;
                  return [
                    '${e.key + 1}',
                    s.studentNameMr,
                    '${s.genderTextMr} / ${s.casteCategory}',
                    isElig ? 'पात्र' : 'अपात्र',
                    rec?.set1Given == true ? 'वाटप ✓' : 'शिल्लक',
                    rec?.set2Given == true ? 'वाटप ✓' : 'शिल्लक',
                    rec?.mode ?? '-',
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 24),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('वर्गशिक्षक स्वाक्षरी', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('मुख्याध्यापक स्वाक्षरी व शिक्का', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                ],
              ),
            ];
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
        name: 'Uniform_Register_Std_${state.selectedStd}.pdf',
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
