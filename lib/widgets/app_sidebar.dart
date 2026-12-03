import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_translations.dart';
import '../core/services/app_update_service.dart';
import '../providers/app_state_provider.dart';
import 'school_logo_widget.dart';
import 'user_profile_modal.dart';

class AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final school = state.school;

    return Container(
      width: 280,
      color: AppColors.sidebarBg,
      child: Column(
        children: [
          // Header / School Branding
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SchoolLogoWidget(
                      logoUrl:
                          (school.softwareLogoUrl != null &&
                              school.softwareLogoUrl!.isNotEmpty)
                          ? school.softwareLogoUrl
                          : 'assets/images/isecure_favicon.png',
                      size: 44,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'iSecure EduMaster',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            school.schoolName.isNotEmpty
                                ? school.schoolName
                                : 'iSecure Systems Pvt. Ltd.',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Current Academic Year Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 13,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          context.trParams('academic_year_prefix', {
                            'year': state.currentYear.yearName,
                          }),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.teal.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          context.trParams('semester_short', {
                            'sem': '${state.selectedSemester}',
                          }),
                          style: const TextStyle(
                            color: AppColors.tealLight,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Current Logged In User Profile & Logout
                if (state.currentUser != null) ...[
                  const SizedBox(height: 10),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => UserProfileModal.show(context),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: state.currentUser!.isAdmin
                                ? const Color(0xFF3B82F6)
                                : const Color(0xFF10B981),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: state.currentUser!.isSuperAdmin
                                  ? const Color(0xFFDC2626)
                                  : (state.currentUser!.isAdmin
                                        ? const Color(0xFF2563EB)
                                        : const Color(0xFF059669)),
                              child: Icon(
                                state.currentUser!.isSuperAdmin
                                    ? Icons.security
                                    : (state.currentUser!.isAdmin
                                          ? Icons.admin_panel_settings
                                          : Icons.person),
                                size: 15,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.currentUser!.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    state.currentUser!.isSuperAdmin
                                        ? context.tr('superadmin_full_badge')
                                        : (state.currentUser!.isAdmin
                                              ? context.trParams(
                                                  'admin_full_badge',
                                                  {
                                                    'role': context.tr(
                                                      state.currentUser!
                                                              .isHeadmaster
                                                          ? 'role_headmaster'
                                                          : 'role_admin',
                                                    ),
                                                  },
                                                )
                                              : state
                                                    .currentUser!
                                                    .localizedAllocationSummary(
                                                      state.currentLanguage,
                                                    )),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: state.currentUser!.isSuperAdmin
                                          ? const Color(0xFFFCA5A5)
                                          : (state.currentUser!.isAdmin
                                                ? const Color(0xFF93C5FD)
                                                : const Color(0xFF6EE7B7)),
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.logout,
                                size: 15,
                                color: Color(0xFFF87171),
                              ),
                              tooltip: context.tr('logout'),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () => _confirmLogout(context, state),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Language Switcher Strip (Marathi, English, Hindi)
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Row(
                      children: AppTranslations.supportedLanguages.map((lang) {
                        final code = lang['code']!;
                        final isSelected = state.currentLanguage == code;
                        return Expanded(
                          child: InkWell(
                            onTap: () {
                              state.setLanguage(code);
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppTranslations.tr(
                                        'language_changed_toast',
                                        code,
                                      ),
                                    ),
                                    duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(lang['flag']!, style: const TextStyle(fontSize: 10)),
                                    const SizedBox(width: 3),
                                    Text(
                                      lang['name']!,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.white70,
                                        fontSize: 10,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Global Selection Controls (hidden for student and peon accounts)
          if (!(state.currentUser?.isStudent ?? false) &&
              !(state.currentUser?.isPeon ?? false))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: const Color(0xFF0B1120),
              child: Row(
                children: [
                  Expanded(
                    child: _buildDropdownFilter<int>(
                      label: context.tr('standard'),
                      value: state.selectedStd,
                      items: state.availableStandards,
                      display: (val) => context.trParams('std_short', {'std': '$val'}),
                      onChanged: (val) {
                        if (val != null) state.setStandard(val);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildDropdownFilter<String>(
                      label: context.tr('division'),
                      value: state.selectedDiv,
                      items: state.availableDivisions,
                      display: (val) => context.trParams('div_short', {'div': val}),
                      onChanged: (val) {
                        if (val != null) state.setDivision(val);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildDropdownFilter<int>(
                      label: context.tr('semester'),
                      value: state.selectedSemester,
                      items: const [1, 2],
                      display: (val) => context.trParams('semester_short', {'sem': '$val'}),
                      onChanged: (val) {
                        if (val != null) state.setSemester(val);
                      },
                    ),
                  ),
                ],
              ),
            ),

          // Navigation Links
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                if (state.currentUser?.isStudent ?? false) ...[
                  _buildSectionHeader(context.tr('section_student_zone')),
                  _buildNavItem(
                    15,
                    Icons.phone_android_outlined,
                    Icons.phone_android,
                    AppTranslations.menuTitle(15, state.currentLanguage, isStudent: true),
                  ),
                  _buildNavItem(
                    5,
                    Icons.event_available_outlined,
                    Icons.event_available,
                    AppTranslations.menuTitle(5, state.currentLanguage, isStudent: true),
                  ),
                  _buildNavItem(
                    6,
                    Icons.card_membership_outlined,
                    Icons.card_membership,
                    AppTranslations.menuTitle(6, state.currentLanguage, isStudent: true),
                  ),
                  _buildNavItem(
                    25,
                    Icons.badge_outlined,
                    Icons.badge,
                    AppTranslations.menuTitle(25, state.currentLanguage, isStudent: true),
                  ),
                  _buildNavItem(
                    27,
                    Icons.menu_book_outlined,
                    Icons.menu_book,
                    AppTranslations.menuTitle(27, state.currentLanguage, isStudent: true),
                  ),
                ] else if (state.currentUser?.isPeon == true) ...[
                  _buildNavItem(
                    0,
                    Icons.dashboard_outlined,
                    Icons.dashboard,
                    AppTranslations.menuTitle(0, state.currentLanguage),
                  ),
                  _buildNavItem(
                    27,
                    Icons.menu_book_outlined,
                    Icons.menu_book,
                    AppTranslations.menuTitle(27, state.currentLanguage),
                  ),
                  _buildSectionHeader(context.tr('section_zp_registers')),
                  _buildNavItem(
                    21,
                    Icons.inventory_outlined,
                    Icons.inventory,
                    AppTranslations.menuTitle(21, state.currentLanguage),
                  ),
                  _buildNavItem(
                    22,
                    Icons.local_library_outlined,
                    Icons.local_library,
                    AppTranslations.menuTitle(22, state.currentLanguage),
                  ),
                  _buildNavItem(
                    24,
                    Icons.folder_shared_outlined,
                    Icons.folder_shared,
                    AppTranslations.menuTitle(24, state.currentLanguage),
                  ),
                ] else ...[
                  _buildNavItem(
                    0,
                    Icons.dashboard_outlined,
                    Icons.dashboard,
                    AppTranslations.menuTitle(0, state.currentLanguage),
                  ),
                  if (state.currentUser?.isAdmin ?? true)
                    _buildNavItem(
                      1,
                      Icons.tune_outlined,
                      Icons.tune,
                      AppTranslations.menuTitle(1, state.currentLanguage),
                    ),

                  _buildSectionHeader(context.tr('section_cce_pro')),
                  _buildNavItem(
                    2,
                    Icons.people_outline,
                    Icons.people,
                    AppTranslations.menuTitle(2, state.currentLanguage),
                  ),
                  _buildNavItem(
                    3,
                    Icons.calculate_outlined,
                    Icons.calculate,
                    AppTranslations.menuTitle(3, state.currentLanguage),
                  ),
                  _buildNavItem(
                    4,
                    Icons.edit_note_outlined,
                    Icons.edit_note,
                    AppTranslations.menuTitle(4, state.currentLanguage),
                  ),
                  _buildNavItem(
                    5,
                    Icons.event_available_outlined,
                    Icons.event_available,
                    AppTranslations.menuTitle(5, state.currentLanguage),
                  ),
                  _buildNavItem(
                    6,
                    Icons.card_membership_outlined,
                    Icons.card_membership,
                    AppTranslations.menuTitle(6, state.currentLanguage),
                  ),
                  _buildNavItem(
                    7,
                    Icons.table_chart_outlined,
                    Icons.table_chart,
                    AppTranslations.menuTitle(7, state.currentLanguage),
                  ),
                  _buildNavItem(
                    8,
                    Icons.badge_outlined,
                    Icons.badge,
                    AppTranslations.menuTitle(8, state.currentLanguage),
                  ),
                  _buildNavItem(
                    9,
                    Icons.description_outlined,
                    Icons.description,
                    AppTranslations.menuTitle(9, state.currentLanguage),
                  ),
                  _buildNavItem(
                    10,
                    Icons.menu_book_outlined,
                    Icons.menu_book,
                    AppTranslations.menuTitle(10, state.currentLanguage),
                  ),
                  _buildNavItem(
                    11,
                    Icons.history_edu_outlined,
                    Icons.history_edu,
                    AppTranslations.menuTitle(11, state.currentLanguage),
                  ),
                  _buildNavItem(
                    12,
                    Icons.analytics_outlined,
                    Icons.analytics,
                    AppTranslations.menuTitle(12, state.currentLanguage),
                  ),
                  if (state.currentUser?.isAdmin ?? true)
                    _buildNavItem(
                      13,
                      Icons.upgrade_outlined,
                      Icons.upgrade,
                      AppTranslations.menuTitle(13, state.currentLanguage),
                    ),
                  if (state.currentUser?.isAdmin ?? true)
                    _buildNavItem(
                      14,
                      Icons.assignment_ind_outlined,
                      Icons.assignment_ind,
                      AppTranslations.menuTitle(14, state.currentLanguage),
                    ),
                  _buildNavItem(
                    15,
                    Icons.phone_android_outlined,
                    Icons.phone_android,
                    AppTranslations.menuTitle(15, state.currentLanguage),
                  ),
                  _buildNavItem(
                    16,
                    Icons.assignment_outlined,
                    Icons.assignment,
                    AppTranslations.menuTitle(16, state.currentLanguage),
                  ),
                  _buildNavItem(
                    27,
                    Icons.menu_book_outlined,
                    Icons.menu_book,
                    AppTranslations.menuTitle(27, state.currentLanguage),
                  ),

                  _buildSectionHeader(context.tr('section_zp_registers')),
                  _buildNavItem(
                    17,
                    Icons.restaurant_menu_outlined,
                    Icons.restaurant_menu,
                    AppTranslations.menuTitle(17, state.currentLanguage),
                  ),
                  _buildNavItem(
                    18,
                    Icons.auto_stories_outlined,
                    Icons.auto_stories,
                    AppTranslations.menuTitle(18, state.currentLanguage),
                  ),
                  _buildNavItem(
                    19,
                    Icons.assessment_outlined,
                    Icons.assessment,
                    AppTranslations.menuTitle(19, state.currentLanguage),
                  ),
                  _buildNavItem(
                    20,
                    Icons.groups_outlined,
                    Icons.groups,
                    AppTranslations.menuTitle(20, state.currentLanguage),
                  ),
                  _buildNavItem(
                    21,
                    Icons.inventory_outlined,
                    Icons.inventory,
                    AppTranslations.menuTitle(21, state.currentLanguage),
                  ),
                  _buildNavItem(
                    22,
                    Icons.local_library_outlined,
                    Icons.local_library,
                    AppTranslations.menuTitle(22, state.currentLanguage),
                  ),
                  _buildNavItem(
                    23,
                    Icons.event_note_outlined,
                    Icons.event_note,
                    AppTranslations.menuTitle(23, state.currentLanguage),
                  ),
                  _buildNavItem(
                    24,
                    Icons.folder_shared_outlined,
                    Icons.folder_shared,
                    AppTranslations.menuTitle(24, state.currentLanguage),
                  ),
                  _buildNavItem(
                    25,
                    Icons.badge_outlined,
                    Icons.badge,
                    AppTranslations.menuTitle(25, state.currentLanguage),
                  ),
                  _buildNavItem(
                    26,
                    Icons.cloud_sync_outlined,
                    Icons.cloud_sync,
                    AppTranslations.menuTitle(26, state.currentLanguage),
                  ),
                ],
              ],
            ),
          ),

          // Footer Cloud Sync & Online Update status
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Column(
              children: [
                // If update is available, show highlighted update bar
                if (state.availableUpdate?.hasUpdate == true)
                  InkWell(
                    onTap: () => AppUpdateService.showUpdateModal(
                      context,
                      state.availableUpdate!,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF312E81),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.accent),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.rocket_launch,
                            size: 14,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              context.trParams('new_update_badge', {
                                'version': state.availableUpdate!.latestVersion,
                              }),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.download,
                            size: 14,
                            color: AppColors.accent,
                          ),
                        ],
                      ),
                    ),
                  ),

                Row(
                  children: [
                    Icon(
                      state.isCloudConnected
                          ? Icons.cloud_done
                          : Icons.cloud_off,
                      color: state.isCloudConnected
                          ? AppColors.gradeA1
                          : AppColors.textMuted,
                      size: 15,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.isCloudConnected
                            ? context.tr('supabase_connected')
                            : context.tr('offline_mode_safe'),
                        style: TextStyle(
                          color: state.isCloudConnected
                              ? AppColors.gradeA1
                              : AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(
                      Icons.headset_mic_outlined,
                      size: 12,
                      color: AppColors.accent,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'iSecure Help: 9326770568',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'v${AppUpdateService.currentVersion} (b${AppUpdateService.buildNumber})',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: state.isCheckingUpdate
                          ? null
                          : () async {
                              final update = await state.checkForUpdate();
                              if (context.mounted) {
                                if (update != null && update.hasUpdate) {
                                  AppUpdateService.showUpdateModal(
                                    context,
                                    update,
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${context.trRead('software_up_to_date')} (v${AppUpdateService.currentVersion})',
                                      ),
                                      backgroundColor: AppColors.gradeA1,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                }
                              }
                            },
                      child: Text(
                        state.isCheckingUpdate
                            ? context.tr('checking_update')
                            : context.tr('check_update_btn'),
                        style: const TextStyle(
                          color: Color(0xFF93C5FD),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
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
    );
  }

  Widget _buildDropdownFilter<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) display,
    required Function(T?) onChanged,
  }) {
    final effectiveValue = items.contains(value)
        ? value
        : (items.isNotEmpty ? items.first : null);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: effectiveValue,
          isDense: true,
          isExpanded: true,
          dropdownColor: const Color(0xFF1E293B),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          icon: const Icon(
            Icons.arrow_drop_down,
            color: AppColors.textMuted,
            size: 16,
          ),
          items: items.map((T item) {
            return DropdownMenuItem<T>(value: item, child: Text(display(item)));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, AppStateProvider state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.logout, color: Color(0xFFDC2626)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                ctx.tr('sidebar_logout_title'),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Text(
          ctx.trParams('sidebar_logout_confirm', {
            'name': state.currentUser?.name ?? '',
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.tr('cancel_short')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await state.logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: Text(ctx.tr('logout_short')),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData iconOutlined,
    IconData iconFilled,
    String title,
  ) {
    final isSelected = selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: isSelected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onDestinationSelected(index),
          hoverColor: AppColors.sidebarActive,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(
                  isSelected ? iconFilled : iconOutlined,
                  color: isSelected ? Colors.white : AppColors.textMuted,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFFCBD5E1),
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
