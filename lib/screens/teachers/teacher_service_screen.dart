import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/pdf_helper.dart';
import '../../data/models/teacher_service_model.dart';
import '../../providers/app_state_provider.dart';

class TeacherServiceScreen extends StatefulWidget {
  const TeacherServiceScreen({super.key});

  @override
  State<TeacherServiceScreen> createState() => _TeacherServiceScreenState();
}

class _TeacherServiceScreenState extends State<TeacherServiceScreen>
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

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    if (state.currentUser?.isStudent == true || state.currentUser?.isPeon == true) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('शिक्षक सेवा नोंदवही'),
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
                  'या खात्यासाठी शिक्षक रजा व हालचाल नोंदवही उपलब्ध नाही.',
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
            const Icon(Icons.badge, color: Colors.blueAccent, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'शिक्षक रजा खातावणी व हालचाल नोंदवही (Staff Service Register)',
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
            Tab(icon: Icon(Icons.event_note), text: 'किरकोळ रजा खातावणी (CL Balance)'),
            Tab(icon: Icon(Icons.departure_board), text: 'शिक्षक हालचाल नोंदवही (Movement)'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLeavesTab(context, state),
          _buildMovementTab(context, state),
        ],
      ),
    );
  }

  List<dynamic> _activeStaffUsers(AppStateProvider state) {
    return state.users.where((u) => u.isActive && !u.isStudent).toList();
  }

  // ==========================================
  // TAB 1: किरकोळ रजा खातावणी (CL Tracker)
  // ==========================================
  Widget _buildLeavesTab(BuildContext context, AppStateProvider state) {
    final isMobile = MediaQuery.sizeOf(context).width < 760;
    final staffUsers = _activeStaffUsers(state);

    return Padding(
      padding: EdgeInsets.all(isMobile ? 10 : 16),
      child: Column(
        children: [
          // Action Bar
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.work_history, color: AppColors.primary),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'शिक्षक किरकोळ व इतर रजा नोंदवही',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('रजा नोंदवा'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                    onPressed: () => _showAddLeaveDialog(context, state),
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.print, size: 16),
                    label: const Text('रजा खातावणी प्रिंट'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                    onPressed: () => _printLeaveRegister(state),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Teachers Summary Cards
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: staffUsers.map((u) {
                final taken = state.teacherLeaves
                    .where((l) =>
                        (l.teacherId == u.id || l.teacherName.trim() == u.name.trim()) &&
                        (l.leaveType.contains('CL') || l.leaveType.contains('किरकोळ')))
                    .fold<int>(0, (sum, l) => sum + l.totalDays);
                const int totalCl = 12;
                final int balance = (totalCl - taken).clamp(0, totalCl);

                return Container(
                  width: 240,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blueGrey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text(u.roleTextMr, style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: _buildMiniBadge('एकूण CL', '$totalCl', Colors.blue)),
                          Expanded(child: _buildMiniBadge('उपभोगली', '$taken', Colors.red)),
                          Expanded(child: _buildMiniBadge('शिल्लक CL', '$balance', Colors.green)),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Leaves History List
          Expanded(
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 10 : 16),
                child: state.teacherLeaves.isEmpty
                    ? const Center(child: Text('अद्याप कोणतीही रजा नोंदवलेली नाही.'))
                    : ListView.separated(
                        itemCount: state.teacherLeaves.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final l = state.teacherLeaves[index];
                          final statusBadge = Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(4)),
                            child: Text('${l.status} ✓', style: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold, fontSize: 12)),
                          );
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade50,
                              child: const Icon(Icons.person, color: AppColors.primary),
                            ),
                            title: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(l.teacherName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(4)),
                                  child: Text(l.leaveType, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.brown)),
                                ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('कालावधी: ${DateFormat("dd/MM/yyyy").format(l.fromDate)} ते ${DateFormat("dd/MM/yyyy").format(l.toDate)} (${l.totalDays} दिवस) | कारण: ${l.reason}'),
                                if (isMobile) ...[const SizedBox(height: 4), statusBadge],
                              ],
                            ),
                            trailing: isMobile ? null : statusBadge,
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

  Widget _buildMiniBadge(String label, String val, Color color) {
    return Column(
      children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.black54)),
        Text(val, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  void _showAddLeaveDialog(BuildContext context, AppStateProvider state) {
    final staffUsers = _activeStaffUsers(state);
    if (staffUsers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('कोणतेही सक्रिय शिक्षक / कर्मचारी उपलब्ध नाहीत.'), backgroundColor: Colors.red),
      );
      return;
    }

    var selectedUser = staffUsers.first;
    String leaveType = 'किरकोळ रजा (CL)';
    DateTime fromDate = DateTime.now();
    DateTime toDate = DateTime.now();
    final daysCtrl = TextEditingController(text: '1');
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('नवीन रजा नोंद'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedUser.id,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'शिक्षक / कर्मचारी नाव', border: OutlineInputBorder()),
                    items: staffUsers
                        .map<DropdownMenuItem<String>>(
                          (u) => DropdownMenuItem<String>(value: u.id, child: Text(u.name, overflow: TextOverflow.ellipsis)),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() {
                          selectedUser = staffUsers.firstWhere((u) => u.id == val);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: leaveType,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'रजेचा प्रकार', border: OutlineInputBorder()),
                    items: ['किरकोळ रजा (CL)', 'अर्जित रजा (EL)', 'वैद्यकीय रजा (ML)', 'विशेष रजा']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => leaveType = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.date_range, size: 16),
                          label: Text('पासून: ${DateFormat("dd/MM/yy").format(fromDate)}', style: const TextStyle(fontSize: 12)),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: fromDate,
                              firstDate: DateTime(2023),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) {
                              setDialogState(() {
                                fromDate = picked;
                                if (toDate.isBefore(fromDate)) toDate = fromDate;
                                daysCtrl.text = '${toDate.difference(fromDate).inDays + 1}';
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.date_range, size: 16),
                          label: Text('पर्यंत: ${DateFormat("dd/MM/yy").format(toDate)}', style: const TextStyle(fontSize: 12)),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: toDate.isBefore(fromDate) ? fromDate : toDate,
                              firstDate: fromDate,
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) {
                              setDialogState(() {
                                toDate = picked;
                                daysCtrl.text = '${toDate.difference(fromDate).inDays + 1}';
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: daysCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'एकूण दिवस', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'रजेचे कारण', border: OutlineInputBorder())),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('रद्द करा')),
            ElevatedButton(
              onPressed: () async {
                final days = int.tryParse(daysCtrl.text.trim()) ?? 0;
                if (days <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('कृपया वैध दिवस संख्या (1 किंवा जास्त) नोंदवा.'), backgroundColor: Colors.red),
                  );
                  return;
                }
                final rec = TeacherLeaveRecord(
                  id: 'tl_${DateTime.now().millisecondsSinceEpoch}',
                  teacherId: selectedUser.id,
                  teacherName: selectedUser.name,
                  leaveType: leaveType,
                  fromDate: fromDate,
                  toDate: toDate,
                  totalDays: days,
                  reason: reasonCtrl.text.trim().isEmpty ? '-' : reasonCtrl.text.trim(),
                  status: 'मंजूर',
                  appliedDate: DateTime.now(),
                );
                await state.addTeacherLeave(rec);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('जतन करा'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      daysCtrl.dispose();
      reasonCtrl.dispose();
    });
  }

  // ==========================================
  // TAB 2: शिक्षक हालचाल नोंदवही (Movement)
  // ==========================================
  Widget _buildMovementTab(BuildContext context, AppStateProvider state) {
    final isMobile = MediaQuery.sizeOf(context).width < 760;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 10 : 16),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.departure_board, color: AppColors.primary),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text('शिक्षक हालचाल नोंदवही (Movement)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_location_alt),
                label: const Text('हालचाल नोंद करा'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                onPressed: () => _showAddMovementDialog(context, state),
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
                child: state.movementRecords.isEmpty
                    ? const Center(child: Text('कोणतीही हालचाल नोंद उपलब्ध नाही.'))
                    : ListView.separated(
                        itemCount: state.movementRecords.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final m = state.movementRecords[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal.shade50,
                              child: const Icon(Icons.directions_bus, color: Colors.teal),
                            ),
                            title: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(m.teacherName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                                  child: Text('${DateFormat("dd-MM-yyyy").format(m.date)} (${m.departureTime} ते ${m.returnTime})',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                                ),
                              ],
                            ),
                            subtitle: Text('ठिकाण: ${m.destination} | उद्देश: ${m.purpose} | मंजुरी: ${m.approvedBy}'),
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

  void _showAddMovementDialog(BuildContext context, AppStateProvider state) {
    final staffUsers = _activeStaffUsers(state);
    if (staffUsers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('कोणतेही सक्रिय शिक्षक / कर्मचारी उपलब्ध नाहीत.'), backgroundColor: Colors.red),
      );
      return;
    }

    String teacherName = staffUsers.first.name;
    final depCtrl = TextEditingController(text: '११:३० AM');
    final retCtrl = TextEditingController(text: '०३:३० PM');
    final destCtrl = TextEditingController(text: 'गट साधन केंद्र (BRC कार्यालय, पंचायत समिती)');
    final purposeCtrl = TextEditingController(text: 'शासकीय बैठक / U-DISE+ कामकाज');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('शासकीय कामासाठी हालचाल नोंद'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: teacherName,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'शिक्षक / कर्मचारी नाव', border: OutlineInputBorder()),
                    items: staffUsers
                        .map<DropdownMenuItem<String>>(
                          (u) => DropdownMenuItem<String>(value: u.name, child: Text(u.name, overflow: TextOverflow.ellipsis)),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => teacherName = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: depCtrl, decoration: const InputDecoration(labelText: 'निघण्याची वेळ', border: OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: retCtrl, decoration: const InputDecoration(labelText: 'परत आल्याची वेळ', border: OutlineInputBorder()))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: destCtrl, decoration: const InputDecoration(labelText: 'भेट दिलेले ठिकाण', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: purposeCtrl, decoration: const InputDecoration(labelText: 'कामाचे स्वरूप / उद्देश', border: OutlineInputBorder())),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('रद्द करा')),
            ElevatedButton(
              onPressed: () async {
                if (destCtrl.text.trim().isEmpty || purposeCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('कृपया ठिकाण व उद्देश नोंदवा.'), backgroundColor: Colors.red),
                  );
                  return;
                }
                final rec = MovementRegisterRecord(
                  id: 'mov_${DateTime.now().millisecondsSinceEpoch}',
                  teacherName: teacherName,
                  date: DateTime.now(),
                  departureTime: depCtrl.text.trim(),
                  returnTime: retCtrl.text.trim(),
                  destination: destCtrl.text.trim(),
                  purpose: purposeCtrl.text.trim(),
                  approvedBy: state.school.headmasterName.isNotEmpty
                      ? '${state.school.headmasterPrefix} ${state.school.headmasterName}'.trim()
                      : 'मुख्याध्यापक',
                );
                await state.addMovementRecord(rec);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('नोंद करा'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      depCtrl.dispose();
      retCtrl.dispose();
      destCtrl.dispose();
      purposeCtrl.dispose();
    });
  }

  Future<void> _printLeaveRegister(AppStateProvider state) async {
    final theme = await PdfHelper.buildTheme();
    final pdf = pw.Document(theme: theme);
    final school = state.school;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text('महाराष्ट्र शासन - जिल्हा परिषद शिक्षण विभाग', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    pw.Text('शिक्षक किरकोळ रजा खातावणी नोंदवही', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    pw.Text('${school.schoolName} | U-DISE: ${school.udiseCode}', style: const pw.TextStyle(fontSize: 10)),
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
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('शिक्षक नाव', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('रजा प्रकार', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('कालावधी', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('दिवस', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('कारण', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('मंजुरी शेरा', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    ],
                  ),
                  ...state.teacherLeaves.map((l) => pw.TableRow(
                        children: [
                          pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(l.teacherName)),
                          pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(l.leaveType)),
                          pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(DateFormat('dd-MM-yyyy').format(l.fromDate))),
                          pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('${l.totalDays}')),
                          pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(l.reason)),
                          pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('मंजूर ✓')),
                        ],
                      )),
                ],
              ),
              pw.Spacer(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('शिक्षक स्वाक्षरी', style: const pw.TextStyle(fontSize: 10)),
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
      name: 'Teacher_Leave_Register.pdf',
    );
  }
}
