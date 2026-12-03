import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/pdf_helper.dart';
import '../../data/models/admin_registers_model.dart';
import '../../data/models/student_model.dart';
import '../../providers/app_state_provider.dart';

class InwardOutwardHealthScreen extends StatefulWidget {
  const InwardOutwardHealthScreen({super.key});

  @override
  State<InwardOutwardHealthScreen> createState() =>
      _InwardOutwardHealthScreenState();
}

class _InwardOutwardHealthScreenState extends State<InwardOutwardHealthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    if (state.currentUser?.isStudent == true) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('आवक-जावक व आरोग्य नोंदवही'),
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
                  'विद्यार्थी / पालक खात्यासाठी आवक-जावक व आरोग्य नोंदवही उपलब्ध नाही.',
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.folder_shared, color: Colors.blueAccent, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'शासकीय आवक-जावक व विद्यार्थी आरोग्य तपासणी (RBSK)',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: isMobile ? 14.5 : 18),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: isMobile,
          tabAlignment: isMobile ? TabAlignment.start : null,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.move_to_inbox), text: 'शासकीय आवक वही (Inward)'),
            Tab(icon: Icon(Icons.outbox), text: 'शासकीय जावक वही (Outward)'),
            Tab(icon: Icon(Icons.health_and_safety), text: 'विद्यार्थी आरोग्य तपासणी (Health Card)'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInwardTab(context, state),
          _buildOutwardTab(context, state),
          _buildHealthTab(context, state),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 1: आवक वही (Inward)
  // ==========================================
  Widget _buildInwardTab(BuildContext context, AppStateProvider state) {
    final isMobile = MediaQuery.sizeOf(context).width < 760;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 10 : 16),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.mail, color: AppColors.primary),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'शासकीय आवक पत्रव्यवहार नोंदवही (Inward Register)',
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('नवीन आवक पत्र नोंदवा'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                onPressed: () => _showAddInwardDialog(context, state),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 10 : 16),
                child: state.inwardLetters.isEmpty
                    ? const Center(child: Text('कोणतीही आवक पत्र नोंद उपलब्ध नाही.'))
                    : ListView.separated(
                        itemCount: state.inwardLetters.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final i = state.inwardLetters[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade100,
                              child: Text('${i.inwardNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            title: Text(i.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('दिनांक: ${DateFormat("dd-MM-yyyy").format(i.receivedDate)} | प्रेषक: ${i.senderDetails} | मूळ जा.क्र.: ${i.letterNumber} | कार्यवाही: ${i.actionTaken}'),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddInwardDialog(BuildContext context, AppStateProvider state) {
    final int nextNo = state.inwardLetters.isEmpty
        ? 1
        : state.inwardLetters.map((e) => e.inwardNumber).reduce((a, b) => a > b ? a : b) + 1;
    final senderCtrl = TextEditingController(text: 'मा. गटशिक्षणाधिकारी कार्यालय, पं.स.');
    final letterNoCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    final actionCtrl = TextEditingController(text: 'नोंद घेऊन फाईल केले.');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('नवीन आवक पत्र नोंद (आवक क्र. $nextNo)'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: senderCtrl, decoration: const InputDecoration(labelText: 'प्रेषक कार्यालय / व्यक्ती', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: letterNoCtrl, decoration: const InputDecoration(labelText: 'पत्राचा मूळ जावक क्र. व दिनांक', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: subjectCtrl, decoration: const InputDecoration(labelText: 'पत्राचा विषय', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: actionCtrl, decoration: const InputDecoration(labelText: 'केलेली कार्यवाही / शेरा', border: OutlineInputBorder())),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('रद्द करा')),
          ElevatedButton(
            onPressed: () async {
              if (subjectCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('कृपया पत्राचा विषय नोंदवा.'), backgroundColor: Colors.red),
                );
                return;
              }
              final rec = InwardLetterRecord(
                id: 'in_${DateTime.now().millisecondsSinceEpoch}',
                inwardNumber: nextNo,
                receivedDate: DateTime.now(),
                senderDetails: senderCtrl.text.trim(),
                letterNumber: letterNoCtrl.text.trim(),
                subject: subjectCtrl.text.trim(),
                actionTaken: actionCtrl.text.trim(),
              );
              await state.addInwardLetter(rec);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('जतन करा'),
          ),
        ],
      ),
    ).whenComplete(() {
      senderCtrl.dispose();
      letterNoCtrl.dispose();
      subjectCtrl.dispose();
      actionCtrl.dispose();
    });
  }

  // ==========================================
  // TAB 2: जावक वही (Outward)
  // ==========================================
  Widget _buildOutwardTab(BuildContext context, AppStateProvider state) {
    final isMobile = MediaQuery.sizeOf(context).width < 760;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 10 : 16),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.outbox, color: AppColors.primary),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'शासकीय जावक पत्रव्यवहार नोंदवही (Outward Register)',
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('नवीन जावक पत्र नोंदवा'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                onPressed: () => _showAddOutwardDialog(context, state),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 10 : 16),
                child: state.outwardLetters.isEmpty
                    ? const Center(child: Text('कोणतीही जावक पत्र नोंद उपलब्ध नाही.'))
                    : ListView.separated(
                        itemCount: state.outwardLetters.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final o = state.outwardLetters[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal.shade100,
                              child: Text('${o.outwardNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            title: Text(o.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('पाठविल्याचा दिनांक: ${DateFormat("dd-MM-yyyy").format(o.dispatchDate)} | प्रति: ${o.recipientDetails} | पद्धत: ${o.postalOrDeliveryMode} | शेरा: ${o.remark}'),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddOutwardDialog(BuildContext context, AppStateProvider state) {
    final int nextNo = state.outwardLetters.isEmpty
        ? 1
        : state.outwardLetters.map((e) => e.outwardNumber).reduce((a, b) => a > b ? a : b) + 1;
    final recipientCtrl = TextEditingController(text: 'मा. केंद्रप्रमुख सो., केंद्र शाळा');
    final subjectCtrl = TextEditingController();
    String mode = 'थेट हस्ते';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('नवीन जावक पत्र नोंद (जावक क्र. $nextNo)'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: recipientCtrl, decoration: const InputDecoration(labelText: 'प्रति / कोणास पाठवले', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: subjectCtrl, decoration: const InputDecoration(labelText: 'पत्राचा विषय', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: mode,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'टपाल पाठवण्याची पद्धत', border: OutlineInputBorder()),
                    items: ['थेट हस्ते', 'नोंदणीकृत पोस्ट (Speed Post)', 'ईमेल'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => mode = val);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('रद्द करा')),
            ElevatedButton(
              onPressed: () async {
                if (subjectCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('कृपया पत्राचा विषय नोंदवा.'), backgroundColor: Colors.red),
                  );
                  return;
                }
                final rec = OutwardLetterRecord(
                  id: 'out_${DateTime.now().millisecondsSinceEpoch}',
                  outwardNumber: nextNo,
                  dispatchDate: DateTime.now(),
                  recipientDetails: recipientCtrl.text.trim(),
                  subject: subjectCtrl.text.trim(),
                  postalOrDeliveryMode: mode,
                  remark: 'पोच प्रत दाखल',
                );
                await state.addOutwardLetter(rec);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('जतन करा'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      recipientCtrl.dispose();
      subjectCtrl.dispose();
    });
  }

  List<StudentModel> _scopedHealthStudents(AppStateProvider state) {
    return state
        .getCurrentYearStudents(scoped: true)
        .where((s) =>
            !s.isLeftSchool &&
            s.standard == state.selectedStd &&
            s.division == state.selectedDiv)
        .toList();
  }

  StudentHealthRecord? _findHealthRecord(AppStateProvider state, String studentId) {
    for (final h in state.studentHealthRecords) {
      if (h.studentId == studentId) return h;
    }
    return null;
  }

  // ==========================================
  // TAB 3: विद्यार्थी आरोग्य तपासणी (RBSK)
  // ==========================================
  Widget _buildHealthTab(BuildContext context, AppStateProvider state) {
    if (state.currentUser?.isPeon == true) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 48, color: Colors.redAccent),
              SizedBox(height: 10),
              Text(
                'विद्यार्थी आरोग्य तपासणी नोंदी केवळ वर्गशिक्षक व मुख्याध्यापकांसाठी मर्यादित आहेत.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    final isMobile = MediaQuery.sizeOf(context).width < 760;
    final students = _scopedHealthStudents(state);

    return Padding(
      padding: EdgeInsets.all(isMobile ? 10 : 16),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.health_and_safety, color: Colors.red),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'इयत्ता ${state.selectedStd} वी (${state.selectedDiv}) - राष्ट्रीय बाल स्वास्थ्य कार्यक्रम (RBSK) आरोग्य तपासणी',
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.print, size: 16),
                label: const Text('आरोग्य कार्ड्स प्रिंट'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                onPressed: students.isEmpty ? null : () => _printHealthCards(state, students),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 10 : 16),
                child: students.isEmpty
                    ? const Center(child: Text('कोणतेही विद्यार्थी उपलब्ध नाहीत.'))
                    : ListView.separated(
                        itemCount: students.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final stu = students[index];
                          final saved = _findHealthRecord(state, stu.id);
                          final rec = saved ??
                              StudentHealthRecord(
                                id: 'hlth_${stu.id}',
                                studentId: stu.id,
                                studentName: stu.studentNameMr,
                                standard: stu.standard,
                                division: stu.division,
                                heightCm: 0,
                                weightKg: 0,
                                bloodGroup: 'माहित नाही',
                                hemoglobin: 0,
                                visionTest: 'सामान्य',
                                checkupDate: DateTime.now(),
                              );

                          final editBtn = ElevatedButton.icon(
                            icon: const Icon(Icons.edit, size: 16),
                            label: Text(saved == null ? 'नोंद भरा' : 'नोंद बदला'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                            onPressed: () => _showEditHealthDialog(context, state, stu, rec),
                          );

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                            leading: CircleAvatar(
                              backgroundColor: saved != null ? Colors.red.shade50 : Colors.grey.shade200,
                              child: Text(
                                saved != null ? rec.bloodGroup : '-',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                  color: saved != null ? Colors.red : Colors.grey.shade700,
                                ),
                              ),
                            ),
                            title: Text(stu.studentNameMr, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  saved == null
                                      ? 'आरोग्य तपासणी नोंद अद्याप भरलेली नाही (Pending)'
                                      : 'उंची: ${rec.heightCm} cm | वजन: ${rec.weightKg} kg | BMI: ${rec.bmi.toStringAsFixed(1)} | हिमोग्लोबिन: ${rec.hemoglobin} g/dL | दृष्टी: ${rec.visionTest}',
                                ),
                                if (isMobile) ...[const SizedBox(height: 6), editBtn],
                              ],
                            ),
                            trailing: isMobile ? null : editBtn,
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditHealthDialog(
      BuildContext context, AppStateProvider state, StudentModel stu, StudentHealthRecord rec) {
    final heightCtrl = TextEditingController(text: rec.heightCm > 0 ? '${rec.heightCm}' : '');
    final weightCtrl = TextEditingController(text: rec.weightKg > 0 ? '${rec.weightKg}' : '');
    final bgOptions = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-', 'माहित नाही'];
    String bloodGroup = bgOptions.contains(rec.bloodGroup) ? rec.bloodGroup : 'माहित नाही';
    final hbCtrl = TextEditingController(text: rec.hemoglobin > 0 ? '${rec.hemoglobin}' : '');
    final visionOptions = ['सामान्य', 'चष्मा आवश्यक', 'दोष आढळला'];
    String vision = visionOptions.contains(rec.visionTest) ? rec.visionTest : 'सामान्य';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('${stu.studentNameMr} - आरोग्य नोंद'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: heightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'उंची (cm)', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'वजन (kg)', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: bloodGroup,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'रक्तगट', border: OutlineInputBorder()),
                          items: bgOptions
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (val) => setDialogState(() => bloodGroup = val ?? 'माहित नाही'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: hbCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'हिमोग्लोबिन (Hb)', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: vision,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'दृष्टीदोष', border: OutlineInputBorder()),
                    items: visionOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (val) => setDialogState(() => vision = val ?? 'सामान्य'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('रद्द करा')),
            ElevatedButton(
              onPressed: () async {
                final h = double.tryParse(heightCtrl.text.trim()) ?? 0.0;
                final w = double.tryParse(weightCtrl.text.trim()) ?? 0.0;
                final hb = double.tryParse(hbCtrl.text.trim()) ?? 0.0;
                if (h <= 0 || w <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('कृपया वैध उंची व वजन नोंदवा.'), backgroundColor: Colors.red),
                  );
                  return;
                }
                final updated = StudentHealthRecord(
                  id: rec.id,
                  studentId: stu.id,
                  studentName: stu.studentNameMr,
                  standard: stu.standard,
                  division: stu.division,
                  heightCm: h,
                  weightKg: w,
                  bloodGroup: bloodGroup,
                  hemoglobin: hb,
                  visionTest: vision,
                  checkupDate: DateTime.now(),
                );
                await state.saveHealthRecord(updated);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('जतन करा'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      heightCtrl.dispose();
      weightCtrl.dispose();
      hbCtrl.dispose();
    });
  }

  Future<void> _printHealthCards(AppStateProvider state, List<StudentModel> students) async {
    final theme = await PdfHelper.buildTheme();
    final pdf = pw.Document(theme: theme);
    final school = state.school;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context ctx) {
          return [
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text('सार्वजनिक आरोग्य विभाग व शालेय शिक्षण विभाग, महाराष्ट्र', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text('राष्ट्रीय बाल स्वास्थ्य कार्यक्रम (RBSK) - शालेय आरोग्य तपासणी पत्रक', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.Text('${school.schoolName} | U-DISE: ${school.udiseCode} | इयत्ता: ${state.selectedStd} वी (${state.selectedDiv})', style: const pw.TextStyle(fontSize: 10)),
                  pw.Divider(thickness: 1),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('अ.क्र.', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('विद्यार्थ्याचे नाव', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('उंची (cm)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('वजन (kg)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('रक्तगट', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('Hb (g/dL)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('दृष्टीदोष', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('तपासणी शेरा', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  ],
                ),
                ...students.asMap().entries.map((e) {
                  final idx = e.key + 1;
                  final s = e.value;
                  final h = _findHealthRecord(state, s.id);
                  return pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('$idx')),
                      pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(s.studentNameMr)),
                      pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(h != null ? h.heightCm.toStringAsFixed(1) : '-')),
                      pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(h != null ? h.weightKg.toStringAsFixed(1) : '-')),
                      pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(h?.bloodGroup ?? '-')),
                      pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(h != null ? h.hemoglobin.toStringAsFixed(1) : '-')),
                      pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(h?.visionTest ?? '-')),
                      pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(h == null ? 'प्रलंबित' : (h.hemoglobin >= 11 && h.visionTest == 'सामान्य' ? 'निरोगी' : 'पाठपुरावा'))),
                    ],
                  );
                }),
              ],
            ),
            pw.SizedBox(height: 28),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('आरोग्य तपासणी अधिकारी (RBSK वैद्यकीय अधिकारी)', style: const pw.TextStyle(fontSize: 10)),
                pw.Text('मुख्याध्यापक स्वाक्षरी व शिक्का', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'RBSK_Health_Register.pdf',
    );
  }
}

