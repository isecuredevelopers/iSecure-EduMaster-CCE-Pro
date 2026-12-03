import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myschool/core/localization/app_translations.dart';
import 'package:myschool/providers/app_state_provider.dart';
import 'package:myschool/screens/auth/login_screen.dart';
import 'package:myschool/screens/dashboard/dashboard_screen.dart';
import 'package:myschool/screens/portal/student_parent_portal_screen.dart';
import 'package:myschool/widgets/app_sidebar.dart';
import 'package:myschool/widgets/language_selector_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppTranslations Tests', () {
    test('Supported languages include Marathi, English, Hindi', () {
      expect(AppTranslations.supportedLanguages.length, 3);
      final codes = AppTranslations.supportedLanguages
          .map((l) => l['code'])
          .toList();
      expect(
        codes,
        containsAll([
          AppTranslations.marathi,
          AppTranslations.english,
          AppTranslations.hindi,
        ]),
      );
    });

    test('Language names resolve correctly', () {
      expect(AppTranslations.getLanguageName('mr'), 'मराठी');
      expect(AppTranslations.getLanguageName('en'), 'English');
      expect(AppTranslations.getLanguageName('hi'), 'हिंदी');
    });

    test('Translation keys exist for mr, en, and hi', () {
      final keys = [
        'dashboard',
        'students_list',
        'marks_entry',
        'ebooks_library',
        'select_language',
        'user_profile',
        'role_teacher',
        'role_admin',
        'stat_total_students',
        'app_language_settings',
      ];

      for (final key in keys) {
        final mr = AppTranslations.tr(key, 'mr');
        final en = AppTranslations.tr(key, 'en');
        final hi = AppTranslations.tr(key, 'hi');

        expect(
          mr.isNotEmpty,
          true,
          reason: 'mr translation for $key should not be empty',
        );
        expect(
          en.isNotEmpty,
          true,
          reason: 'en translation for $key should not be empty',
        );
        expect(
          hi.isNotEmpty,
          true,
          reason: 'hi translation for $key should not be empty',
        );
        expect(mr != en, true, reason: 'mr and en should differ for $key');
      }
    });

    test(
      'screenTitle resolves translated title for staff and student indexes',
      () {
        expect(AppTranslations.screenTitle(0, 'mr'), 'डॅशबोर्ड');
        expect(AppTranslations.screenTitle(0, 'en'), 'Dashboard');
        expect(AppTranslations.screenTitle(0, 'hi'), 'डैशबोर्ड');

        expect(AppTranslations.screenTitle(27, 'mr'), contains('ई-पुस्तके'));
        expect(AppTranslations.screenTitle(27, 'en'), contains('E-Books'));

        // Student portal index 15
        expect(
          AppTranslations.screenTitle(15, 'mr', isStudent: true),
          contains('पोर्टल'),
        );
        expect(
          AppTranslations.screenTitle(15, 'en', isStudent: true),
          contains('Portal'),
        );
      },
    );
  });

  group('AppStateProvider Language State & Persistence Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Default language is Marathi (mr)', () {
      final provider = AppStateProvider();
      expect(provider.currentLanguage, 'mr');
    });

    test(
      'setLanguage updates currentLanguage and saves to SharedPreferences',
      () async {
        final provider = AppStateProvider();
        expect(provider.currentLanguage, 'mr');

        await provider.setLanguage('en');
        expect(provider.currentLanguage, 'en');

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('cce_app_language'), 'en');

        await provider.setLanguage('hi');
        expect(provider.currentLanguage, 'hi');
        expect(prefs.getString('cce_app_language'), 'hi');
      },
    );
  });

  group('LanguageSelectorSheet Widget Tests', () {
    Future<AppStateProvider> pumpSheetAtSize(
      WidgetTester tester,
      Size size,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final provider = AppStateProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            theme: ThemeData(useMaterial3: true),
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: ElevatedButton(
                    onPressed: () => LanguageSelectorSheet.show(context),
                    child: const Text('Open Language Sheet'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Language Sheet'));
      await tester.pumpAndSettle();
      return provider;
    }

    testWidgets(
      'Renders without bottom overflow on compact desktop viewport (1280x660)',
      (WidgetTester tester) async {
        await pumpSheetAtSize(tester, const Size(1280, 660));

        expect(find.byType(LanguageSelectorSheet), findsOneWidget);
        expect(find.text('मराठी'), findsOneWidget);
        expect(find.text('English'), findsNWidgets(2));
        expect(find.text('हिंदी'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Scrolls without overflow on very short viewport and switches language',
      (WidgetTester tester) async {
        final provider = await pumpSheetAtSize(tester, const Size(320, 360));

        expect(find.byType(LanguageSelectorSheet), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text('Hindi'));
        await tester.tap(find.text('Hindi'));
        await tester.pumpAndSettle();

        expect(provider.currentLanguage, AppTranslations.hindi);
        expect(find.byType(LanguageSelectorSheet), findsNothing);
      },
    );
  });

  group('Dynamic Runtime Language Switching Tests', () {
    testWidgets(
      'Switching language immediately translates LoginScreen (Windows staff mode)',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final provider = AppStateProvider();
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: provider,
            child: const MaterialApp(home: LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('प्रणालीमध्ये प्रवेश करा (Sign In)'), findsOneWidget);
        expect(find.text('लॉगिन करा (Sign In)'), findsOneWidget);

        // Open LanguageSelectorSheet from LoginScreen and switch to English
        await tester.tap(find.text('🚩 मराठी'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('English').first);
        await tester.pumpAndSettle();

        expect(provider.currentLanguage, AppTranslations.english);
        expect(find.text('Sign In to System'), findsOneWidget);
        expect(find.text('Sign In'), findsOneWidget);
        expect(find.text('Username / Login ID'), findsOneWidget);
        expect(find.text('Key Capabilities:'), findsOneWidget);

        // Switch to Hindi
        await tester.tap(find.text('🇬🇧 English'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('हिंदी'));
        await tester.pumpAndSettle();

        expect(provider.currentLanguage, AppTranslations.hindi);
        expect(find.text('प्रणाली में लॉगिन करें (Sign In)'), findsOneWidget);
        expect(find.text('लॉगिन करें (Sign In)'), findsOneWidget);
        expect(find.text('प्रणाली की मुख्य विशेषताएं:'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'Switching language immediately translates LoginScreen (Android student mode) and StudentParentPortalScreen',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = const Size(480, 850);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final provider = AppStateProvider();
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: provider,
            child: const MaterialApp(home: LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('विद्यार्थी व पालक लॉगिन'), findsOneWidget);

        // Switch to English via LanguageSelectorSheet
        await tester.tap(find.text('🚩 मराठी'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('English').first);
        await tester.pumpAndSettle();

        expect(find.text('Student & Parent Login'), findsOneWidget);
        expect(find.text('Enter Student Portal'), findsOneWidget);

        // Verify StudentParentPortalScreen also renders in English
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: provider,
            child: const MaterialApp(home: StudentParentPortalScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Student & Parent Portal 📱'), findsOneWidget);
        expect(find.text('Attendance Rate'), findsOneWidget);
        expect(find.text('Pending Homework'), findsOneWidget);

        // Switch to Hindi at runtime
        await provider.setLanguage(AppTranslations.hindi);
        await tester.pumpAndSettle();

        expect(find.text('छात्र व अभिभावक पोर्टल 📱'), findsOneWidget);
        expect(find.text('उपस्थिति प्रतिशत'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );

    testWidgets(
      'Switching language immediately translates AppSidebar and DashboardScreen',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final provider = AppStateProvider();
        await provider.login('admin', 'admin');
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: provider,
            child: MaterialApp(
              home: Scaffold(
                body: Row(
                  children: [
                    AppSidebar(
                      selectedIndex: 0,
                      onDestinationSelected: (_) {},
                    ),
                    Expanded(child: DashboardScreen(onNavigate: (_) {})),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('विद्यार्थी यादी (Students)'), findsOneWidget);
        expect(find.text('सॉफ्टवेअर सेटिंग्ज'), findsOneWidget);

        // Switch language to English using Sidebar language pill
        await tester.tap(find.text('English'));
        await tester.pumpAndSettle();

        expect(find.text('Students List'), findsOneWidget);
        expect(find.text('Software Settings'), findsOneWidget);
        expect(find.text('Student Promotion'), findsWidgets);

        // Switch language to Hindi using Sidebar language pill
        await tester.tap(find.text('हिंदी'));
        await tester.pumpAndSettle();

        expect(find.text('छात्र सूची (Students)'), findsOneWidget);
        expect(find.text('सॉफ्टवेयर सेटिंग्स'), findsOneWidget);
      },
    );
  });
}
