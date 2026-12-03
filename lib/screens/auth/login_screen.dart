import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_translations.dart';
import '../../core/services/app_update_service.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/language_selector_sheet.dart';
import '../../widgets/school_logo_widget.dart';
import '../portal/student_parent_portal_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _studentGrCtrl = TextEditingController();
  final _studentPassCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureStudentPass = true;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isStudentLoginMode = false;

  bool get _isWindowsPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  bool get _isAndroidPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool get _showModeSwitcher => !_isWindowsPlatform && !_isAndroidPlatform;

  bool get _effectiveStudentMode => _isAndroidPlatform
      ? true
      : (_isWindowsPlatform ? false : _isStudentLoginMode);

  @override
  void initState() {
    super.initState();
    AppUpdateService.ensurePackageInfoLoaded().then((_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _showModeSwitcher) {
        final isMobile = MediaQuery.of(context).size.width < 800;
        if (isMobile) {
          setState(() {
            _isStudentLoginMode = true;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _studentGrCtrl.dispose();
    _studentPassCtrl.dispose();
    super.dispose();
  }

  void _handleStudentLogin(AppStateProvider state) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final identifier = _studentGrCtrl.text.trim();
    final password = _studentPassCtrl.text.trim();

    final result = await state.loginStudent(identifier, password);

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      if (result['success'] != true) {
        setState(() {
          _errorMessage =
              result['message'] as String? ??
              context.trRead('login_failed_default');
        });
      }
    }
  }

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    final state = context.read<AppStateProvider>();
    final success = await state.login(username, password);

    if (mounted) {
      if (!success) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              state.loginErrorMessage ??
              context.trRead('login_invalid_credentials');
        });
        return;
      }

      final currentUser = state.currentUser;
      if (_isWindowsPlatform && currentUser != null && currentUser.isStudent) {
        await state.logout();
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage = context.trRead('student_login_android_only');
        });
        return;
      }

      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final school = state.school;
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 960;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1D),
      body: Stack(
        children: [
          // Background subtle ambient gradients
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF2563EB).withOpacity(0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            right: -100,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF7C3AED).withOpacity(0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main Layout
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: isDesktop
                    ? _buildDesktopLayout(context, state, school)
                    : _buildCompactLayout(context, state, school),
              ),
            ),
          ),

          // Top-Right Quick Language Selector
          Positioned(
            top: 14,
            right: 14,
            child: SafeArea(
              child: InkWell(
                onTap: () => LanguageSelectorSheet.show(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.currentLanguage == 'mr'
                            ? '🚩 मराठी'
                            : state.currentLanguage == 'hi'
                                ? '🇮🇳 हिंदी'
                                : '🇬🇧 English',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Two-Panel Professional Desktop Layout (Compact & Clean)
  Widget _buildDesktopLayout(BuildContext context, AppStateProvider state, dynamic school) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 860),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1F2937), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Hero Panel
            Expanded(
              flex: 5,
              child: _buildHeroPanel(school, state),
            ),

            // Divider
            Container(width: 1, color: const Color(0xFF1F2937)),

            // Right Login Form Card
            Expanded(
              flex: 6,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
                child: _buildLoginForm(state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Single-Panel Responsive Layout for Smaller Displays
  Widget _buildCompactLayout(BuildContext context, AppStateProvider state, dynamic school) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSchoolMiniHeader(school),
          const SizedBox(height: 14),
          _buildLoginForm(state),
        ],
      ),
    );
  }

  // Left Hero Side with School Crest, Features & Guarantee Badges
  Widget _buildHeroPanel(dynamic school, AppStateProvider state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Brand & School Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SchoolLogoWidget(
                    logoUrl: (school.softwareLogoUrl != null && school.softwareLogoUrl!.isNotEmpty)
                        ? school.softwareLogoUrl
                        : 'assets/images/isecure_favicon.png',
                    size: 42,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
                          ),
                          child: Text(
                            context.tr('motto'),
                            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF93C5FD)),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          school.schoolName.isNotEmpty
                              ? school.schoolName
                              : context.tr('default_school_name'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${school.sansthaName.isNotEmpty ? school.sansthaName : context.tr('default_sanstha_name')} • U-DISE: ${school.udiseCode.isNotEmpty ? school.udiseCode : "27260105501"}',
                style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 16),

              // Feature Highlights List
              Text(
                context.tr('login_key_capabilities'),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFE2E8F0)),
              ),
              const SizedBox(height: 10),
              _buildFeatureRow(
                icon: Icons.calculate_outlined,
                color: const Color(0xFF38BDF8),
                title: context.tr('cap_cce_title'),
                subtitle: context.tr('cap_cce_desc'),
              ),
              const SizedBox(height: 8),
              _buildFeatureRow(
                icon: Icons.history_edu,
                color: const Color(0xFF34D399),
                title: context.tr('cap_lc_title'),
                subtitle: context.tr('cap_lc_desc'),
              ),
              const SizedBox(height: 8),
              _buildFeatureRow(
                icon: Icons.assignment_ind_outlined,
                color: const Color(0xFFFBBF24),
                title: context.tr('cap_alloc_title'),
                subtitle: context.tr('cap_alloc_desc'),
              ),
              const SizedBox(height: 8),
              _buildFeatureRow(
                icon: Icons.cloud_off,
                color: const Color(0xFFA78BFA),
                title: context.tr('cap_offline_title'),
                subtitle: context.tr('cap_offline_desc'),
              ),
            ],
          ),

          // Bottom System Badge
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(color: Color(0xFF334155), height: 18),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'iSecure EduMaster CCE Pro',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        context.trParams('login_version_build', {
                          'version': AppUpdateService.currentVersion,
                          'build': AppUpdateService.buildNumber,
                        }),
                        style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF475569)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.headset_mic_outlined, size: 12, color: Color(0xFF38BDF8)),
                        SizedBox(width: 5),
                        Text(
                          'Help: 9326770568',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFFE2E8F0)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: color.withOpacity(0.14),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 9.5, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSchoolMiniHeader(dynamic school) {
    return Column(
      children: [
        SchoolLogoWidget(
          logoUrl: (school.softwareLogoUrl != null && school.softwareLogoUrl!.isNotEmpty)
              ? school.softwareLogoUrl
              : 'assets/images/isecure_favicon.png',
          size: 48,
          borderRadius: BorderRadius.circular(12),
        ),
        const SizedBox(height: 8),
        Text(
          school.schoolName.isNotEmpty
              ? school.schoolName
              : context.tr('default_school_name'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 2),
        Text(
          '${context.tr('motto')} • iSecure EduMaster CCE Pro',
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
        ),
      ],
    );
  }

  // Right Side Login Form Widget (Compact)
  Widget _buildLoginForm(AppStateProvider state) {
    final isStudentMode = _effectiveStudentMode;
    final showSwitcher = _showModeSwitcher;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isStudentMode
                          ? context.tr('login_student_title')
                          : context.tr('login_staff_title'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isStudentMode
                          ? context.tr('login_student_subtitle')
                          : context.tr('login_staff_subtitle'),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_month, size: 12, color: Color(0xFF1D4ED8)),
                    const SizedBox(width: 4),
                    Text(
                      context.trParams('academic_year_short', {
                        'year': state.currentYear.yearName,
                      }),
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (showSwitcher) ...[
            // Portal / Staff Mode Switcher Tabs (non-Windows / non-Android platforms)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              padding: const EdgeInsets.all(3),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isStudentLoginMode = true;
                          _errorMessage = null;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: isStudentMode ? const Color(0xFF0284C7) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: isStudentMode
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF0284C7).withOpacity(0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.school,
                              size: 15,
                              color: isStudentMode ? Colors.white : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                context.tr('tab_student_parent'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isStudentMode ? Colors.white : const Color(0xFF64748B),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isStudentLoginMode = false;
                          _errorMessage = null;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: !isStudentMode ? const Color(0xFF2563EB) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: !isStudentMode
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF2563EB).withOpacity(0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.admin_panel_settings,
                              size: 15,
                              color: !isStudentMode ? Colors.white : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                context.tr('tab_teacher_staff'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: !isStudentMode ? Colors.white : const Color(0xFF64748B),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ] else
            const SizedBox(height: 4),

          // Error Alert Banner
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, size: 16, color: Color(0xFFDC2626)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFB91C1C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          if (isStudentMode) ...[
            // Student Login Form - ZERO ROLES SHOWN
            Text(
              context.tr('student_gr_label'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _studentGrCtrl,
              keyboardType: TextInputType.text,
              enableSuggestions: false,
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
              autofillHints: null,
              spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: context.tr('student_gr_hint'),
                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.normal),
                prefixIcon: const Icon(Icons.badge_outlined, size: 18, color: Color(0xFF0284C7)),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.6),
                ),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? context.trRead('student_gr_required')
                  : null,
            ),
            const SizedBox(height: 8),

            Text(
              context.tr('student_pass_label'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _studentPassCtrl,
              obscureText: _obscureStudentPass,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: context.tr('student_pass_hint'),
                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.normal),
                prefixIcon: const Icon(Icons.lock_outline, size: 18, color: Color(0xFF0284C7)),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureStudentPass ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 18,
                    color: const Color(0xFF64748B),
                  ),
                  tooltip: _obscureStudentPass
                      ? context.tr('show_password')
                      : context.tr('hide_password'),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    setState(() => _obscureStudentPass = !_obscureStudentPass);
                  },
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.6),
                ),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? context.trRead('student_pass_required')
                  : null,
              onFieldSubmitted: (_) => _handleStudentLogin(state),
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 15, color: Color(0xFF0284C7)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.tr('student_login_info'),
                      style: const TextStyle(fontSize: 10.5, color: Color(0xFF0369A1), height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Student Submit Button
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => _handleStudentLogin(state),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: const Color(0xFF0284C7).withOpacity(0.35),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.school, size: 17),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              context.tr('student_login_submit'),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.2),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ] else ...[
            // Staff Login Form (Teachers, HM, Peon, Admin, Superadmin)
            Text(
              context.tr('staff_username_label'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _usernameCtrl,
              keyboardType: TextInputType.text,
              enableSuggestions: false,
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
              autofillHints: null,
              spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: context.tr('staff_username_hint'),
                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.normal),
                prefixIcon: const Icon(Icons.person_outline, size: 18, color: Color(0xFF2563EB)),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.6),
                ),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? context.trRead('staff_username_required')
                  : null,
            ),
            const SizedBox(height: 8),

            // Password Field
            Text(
              context.tr('staff_pass_label'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: context.tr('staff_pass_hint'),
                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.normal),
                prefixIcon: const Icon(Icons.lock_outline, size: 18, color: Color(0xFF2563EB)),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 18,
                    color: const Color(0xFF64748B),
                  ),
                  tooltip: _obscurePassword
                      ? context.tr('show_password')
                      : context.tr('hide_password'),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.6),
                ),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? context.trRead('staff_pass_required')
                  : null,
              onFieldSubmitted: (_) => _handleLogin(),
            ),
            const SizedBox(height: 14),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D6EFD),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: const Color(0xFF0D6EFD).withOpacity(0.35),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.login, size: 17),
                          const SizedBox(width: 8),
                          Text(
                            context.tr('staff_login_submit'),
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, letterSpacing: 0.2),
                          ),
                        ],
                      ),
              ),
            ),
          ],
          if (showSwitcher) ...[
            const SizedBox(height: 10),

            // Divider with "किंवा"
            Row(
              children: [
                const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    context.tr('or_divider'),
                    style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600),
                  ),
                ),
                const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
              ],
            ),
            const SizedBox(height: 8),

            // Direct Student & Parent Portal Access Button
            SizedBox(
              width: double.infinity,
              height: 38,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E88E5),
                  side: const BorderSide(color: Color(0xFF1E88E5), width: 1.2),
                  backgroundColor: const Color(0xFFF0F9FF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const StudentParentPortalScreen()),
                  );
                },
                icon: const Icon(Icons.school, size: 17, color: Color(0xFF1E88E5)),
                label: Text(
                  context.tr('direct_portal_preview'),
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),

          // Security footnote
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(Icons.shield_outlined, size: 12, color: Color(0xFF94A3B8)),
                const SizedBox(width: 5),
                Text(
                  context.tr('security_footnote'),
                  style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
