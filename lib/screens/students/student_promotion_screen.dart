import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_translations.dart';
import '../../providers/app_state_provider.dart';

class StudentPromotionScreen extends StatefulWidget {
  const StudentPromotionScreen({super.key});

  @override
  State<StudentPromotionScreen> createState() => _StudentPromotionScreenState();
}

class _StudentPromotionScreenState extends State<StudentPromotionScreen> {
  int _sourceStd = 1;
  int _targetStd = 2;
  String? _targetYearId;
  bool _initialized = false;

  String _tr(String lang, String mr, String en, String hi) {
    if (lang == AppTranslations.english) return en;
    if (lang == AppTranslations.hindi) return hi;
    return mr;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = context.read<AppStateProvider>();
      _sourceStd = state.selectedStd < 8 ? state.selectedStd : 7;
      _targetStd = (_sourceStd + 1).clamp(2, 8);
      final otherYear = state.academicYears.where((y) => y.id != state.currentYear.id).firstOrNull;
      _targetYearId = otherYear?.id ?? (state.academicYears.isNotEmpty ? state.academicYears.first.id : null);
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final lang = state.currentLanguage;
    final isMobile = MediaQuery.of(context).size.width < 700;

    if (!state.isAdminOrTestContext) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            _tr(lang, 'विद्यार्थी वर्गोन्नती', 'Student Promotion', 'विद्यार्थी पदोन्नति'),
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
                    'वर्गोन्नती प्रक्रिया केवळ मुख्याध्यापक / प्रशासक करू शकतात.',
                    'Only school administrators can run annual student promotion.',
                    'वार्षिक विद्यार्थी पदोन्नति केवल प्रशासक ही कर सकते हैं।',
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

    final validSourceStds = state.availableStandards.where((s) => s < 8).toList();
    final safeSourceStd = validSourceStds.contains(_sourceStd)
        ? _sourceStd
        : (validSourceStds.isNotEmpty ? validSourceStds.first : 1);
    final targetStds = [2, 3, 4, 5, 6, 7, 8];
    final safeTargetStd = targetStds.contains(_targetStd) && _targetStd > safeSourceStd
        ? _targetStd
        : (safeSourceStd + 1).clamp(2, 8);

    final validTargetYears = state.academicYears.map((y) => y.id).toList();
    final safeTargetYearId = validTargetYears.contains(_targetYearId)
        ? _targetYearId
        : (validTargetYears.isNotEmpty ? validTargetYears.first : null);
    final isSameYear = safeTargetYearId == state.currentYear.id;

    final studentsToPromote = state.accessibleStudents
        .where((s) =>
            s.standard == safeSourceStd &&
            s.academicYearId == state.currentYear.id &&
            !s.isLeftSchool &&
            !s.isPromoted)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _tr(
            lang,
            'विद्यार्थी वर्गोन्नती (Student Promotion / Year Migration)',
            'Student Promotion / Year Migration',
            'विद्यार्थी पदोन्नति / सत्र स्थानांतरण',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.upgrade, color: AppColors.teal, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _tr(
                                  lang,
                                  'वार्षिक वर्गोन्नती प्रक्रिया (Annual Promotion Process)',
                                  'Annual Promotion Process',
                                  'वार्षिक पदोन्नति प्रक्रिया',
                                ),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                _tr(
                                  lang,
                                  'शैक्षणिक वर्ष संपल्यानंतर उत्तीर्ण विद्यार्थ्यांना पुढील वर्गात स्थलांतरित करा.',
                                  'Promote eligible students to the next standard and academic year.',
                                  'शैक्षणिक वर्ष समाप्त होने के बाद उत्तीर्ण विद्यार्थियों को अगली कक्षा में पदोन्नत करें।',
                                ),
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 28),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final stack = constraints.maxWidth < 680;
                        final srcDropdown = DropdownButtonFormField<int>(
                          value: validSourceStds.contains(safeSourceStd) ? safeSourceStd : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: _tr(lang, 'सध्याचा वर्ग (Current Standard)', 'Current Standard', 'वर्तमान कक्षा'),
                          ),
                          items: validSourceStds.map((std) {
                            return DropdownMenuItem(
                              value: std,
                              child: Text('इयत्ता $std (${state.currentYear.yearName})', overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _sourceStd = val;
                                _targetStd = (val + 1).clamp(2, 8);
                              });
                            }
                          },
                        );
                        final dstDropdown = DropdownButtonFormField<int>(
                          value: safeTargetStd,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: _tr(lang, 'पुढील वर्ग (Next Standard)', 'Next Standard', 'अगली कक्षा'),
                          ),
                          items: targetStds.where((s) => s > safeSourceStd).map((std) {
                            return DropdownMenuItem(value: std, child: Text('इयत्ता $std'));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _targetStd = val);
                          },
                        );
                        final yearDropdown = DropdownButtonFormField<String>(
                          value: safeTargetYearId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: _tr(lang, 'पुढील शैक्षणिक वर्ष (Target Year)', 'Target Academic Year', 'लक्ष्य शैक्षणिक वर्ष'),
                          ),
                          items: state.academicYears.map((yr) {
                            return DropdownMenuItem(
                              value: yr.id,
                              child: Text(
                                yr.id == state.currentYear.id ? '${yr.yearName} (Current)' : yr.yearName,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _targetYearId = val);
                          },
                        );

                        if (stack) {
                          return Column(
                            children: [
                              srcDropdown,
                              const SizedBox(height: 12),
                              dstDropdown,
                              const SizedBox(height: 12),
                              yearDropdown,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: srcDropdown),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Icon(Icons.arrow_forward, color: AppColors.primary),
                            ),
                            Expanded(child: dstDropdown),
                            const SizedBox(width: 14),
                            Expanded(child: yearDropdown),
                          ],
                        );
                      },
                    ),
                    if (isSameYear) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber.shade400),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _tr(
                                  lang,
                                  'कृपया सध्याच्या शैक्षणिक वर्षापेक्षा वेगळे नवीन वर्ष निवडा (शालेय सेटिंग्जमधून नवीन वर्ष तयार करा).',
                                  'Select a different target academic year than the active year.',
                                  'कृपया सक्रिय शैक्षणिक वर्ष से अलग लक्ष्य वर्ष चुनें।',
                                ),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: isMobile ? double.infinity : null,
                      child: ElevatedButton.icon(
                        onPressed: (studentsToPromote.isEmpty || safeTargetYearId == null || isSameYear)
                            ? null
                            : () async {
                                final count = await state.promoteStudents(
                                  fromStd: safeSourceStd,
                                  toStd: safeTargetStd,
                                  nextYearId: safeTargetYearId,
                                  sourceYearId: state.currentYear.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      _tr(
                                        lang,
                                        '$count विद्यार्थी यशस्वीरित्या इयत्ता $safeTargetStd मध्ये वर्गोन्नत केले!',
                                        '$count students promoted to Std $safeTargetStd!',
                                        '$count विद्यार्थियों को कक्षा $safeTargetStd में पदोन्नत किया गया!',
                                      ),
                                    ),
                                    backgroundColor: AppColors.gradeA1,
                                  ),
                                );
                              },
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(
                          _tr(
                            lang,
                            'इयत्ता $safeSourceStd चे सर्व ${studentsToPromote.length} विद्यार्थी पुढील वर्गात वर्गोन्नत करा',
                            'Promote All ${studentsToPromote.length} Std $safeSourceStd Students',
                            'कक्षा $safeSourceStd के सभी ${studentsToPromote.length} विद्यार्थी पदोन्नत करें',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 14 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr(
                        lang,
                        'इयत्ता $safeSourceStd मधील वर्गोन्नतीस पात्र विद्यार्थी (${studentsToPromote.length}):',
                        'Eligible Students in Std $safeSourceStd (${studentsToPromote.length}):',
                        'कक्षा $safeSourceStd में पात्र विद्यार्थी (${studentsToPromote.length}):',
                      ),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    if (studentsToPromote.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            _tr(
                              lang,
                              'या वर्गात वर्गोन्नतीस पात्र विद्यार्थी उपलब्ध नाहीत.',
                              'No eligible students remaining in this standard.',
                              'इस कक्षा में पदोन्नति के लिए कोई पात्र विद्यार्थी नहीं है।',
                            ),
                            style: const TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: studentsToPromote.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, idx) {
                          final s = studentsToPromote[idx];
                          final name = lang == AppTranslations.english && s.studentNameEn.trim().isNotEmpty
                              ? s.studentNameEn
                              : s.studentNameMr;
                          return ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 13,
                              backgroundColor: AppColors.primaryLight.withOpacity(0.2),
                              child: Text('${s.getRollNo(state.selectedSemester)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                            title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            subtitle: Text('GR: ${s.grNo} • ${s.casteCategory}', style: const TextStyle(fontSize: 11)),
                            trailing: Chip(
                              label: Text(
                                _tr(lang, 'पात्र (Eligible)', 'Eligible', 'पात्र'),
                                style: const TextStyle(color: Colors.white, fontSize: 10),
                              ),
                              backgroundColor: AppColors.gradeA1,
                            ),
                          );
                        },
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
}
