import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myschool/main.dart';
import 'package:myschool/providers/app_state_provider.dart';
import 'package:myschool/screens/auth/login_screen.dart';
import 'package:myschool/screens/portal/student_parent_portal_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Student Dedicated Account & LC Revocation Tests', () {
    test(
      'Student individual login succeeds by GR No and DOB/password',
      () async {
        final provider = AppStateProvider();
        await Future.delayed(const Duration(milliseconds: 100));

        // There should be default students seeded
        expect(provider.students.isNotEmpty, isTrue);
        final student = provider.students.first;

        // Login using GR No and DOB
        final dd = student.dateOfBirth.day.toString().padLeft(2, '0');
        final mm = student.dateOfBirth.month.toString().padLeft(2, '0');
        final yyyy = student.dateOfBirth.year.toString();
        final dobStr = '$dd$mm$yyyy';

        final res = await provider.loginStudent(student.grNo, dobStr);
        expect(res['success'], isTrue);
        expect(provider.currentStudent?.id, equals(student.id));
        expect(provider.currentUser?.username, equals(student.grNo));
        expect(provider.currentUser?.isStudent, isTrue);

        // Logout clears session
        await provider.logout();
        expect(provider.currentStudent, isNull);
        expect(provider.currentUser, isNull);
      },
    );

    test('Default PIN 123 also allows student login', () async {
      final provider = AppStateProvider();
      await Future.delayed(const Duration(milliseconds: 100));
      final student = provider.students.first;

      final res = await provider.loginStudent(student.grNo, '123');
      expect(res['success'], isTrue);
      expect(provider.currentStudent?.id, equals(student.id));
      await provider.logout();
    });

    test(
      'Wrong GR No or wrong password fails gracefully with Marathi message',
      () async {
        final provider = AppStateProvider();
        await Future.delayed(const Duration(milliseconds: 100));
        final student = provider.students.first;

        final resWrongGr = await provider.loginStudent('9999999', '123');
        expect(resWrongGr['success'], isFalse);
        expect(
          resWrongGr['message'],
          contains('कोणताही विद्यार्थी आढळला नाही'),
        );

        final resWrongPass = await provider.loginStudent(
          student.grNo,
          'wrongPass',
        );
        expect(resWrongPass['success'], isFalse);
        expect(resWrongPass['message'], contains('पासवर्ड चुकीचा आहे'));
      },
    );

    test(
      'Issuing School Leaving Certificate (L.C.) revokes app access while retaining Windows records',
      () async {
        final provider = AppStateProvider();
        await Future.delayed(const Duration(milliseconds: 100));
        final student = provider.students.first;
        final totalBefore = provider.students.length;

        // Login student first
        await provider.loginStudent(student.grNo, '123');
        expect(provider.currentStudent?.id, equals(student.id));

        // School issues Leaving Certificate in Windows software
        final lc = provider.getOrCreateLeavingCertificate(student);
        lc.reasonForLeaving = 'दुसऱ्या शाळेत प्रवेशासाठी';
        await provider.issueLeavingCertificate(student, lc);

        // Student is flagged as left school
        expect(student.isLeftSchool, isTrue);
        expect(provider.isStudentLeftSchool(student), isTrue);

        // Active session of student must be automatically revoked (logged out)
        expect(provider.currentStudent, isNull);
        expect(provider.currentUser, isNull);

        // Subsequent login attempt by left student MUST BE BLOCKED
        final loginAttempt = await provider.loginStudent(student.grNo, '123');
        expect(loginAttempt['success'], isFalse);
        expect(loginAttempt['isLeft'], isTrue);
        expect(loginAttempt['message'], contains('शाळा सोडल्याचा दाखला'));

        // Windows software MUST retain the student's records permanently
        expect(provider.students.length, equals(totalBefore));
        final recordInDb = provider.students.firstWhere(
          (s) => s.id == student.id,
        );
        expect(recordInDb.isLeftSchool, isTrue);
        expect(recordInDb.lcNo, isNotNull);
        expect(recordInDb.leavingDate, isNotNull);
      },
    );

    test(
      'Administrative LC cancellation restores app access if needed',
      () async {
        final provider = AppStateProvider();
        await Future.delayed(const Duration(milliseconds: 100));
        final student = provider.students.first;

        final lc = provider.getOrCreateLeavingCertificate(student);
        await provider.issueLeavingCertificate(student, lc);
        expect(provider.isStudentLeftSchool(student), isTrue);

        // Cancel LC (administrative correction)
        await provider.cancelLeavingCertificate(student);
        expect(provider.isStudentLeftSchool(student), isFalse);

        // Login now succeeds again
        final loginRes = await provider.loginStudent(student.grNo, '123');
        expect(loginRes['success'], isTrue);
        expect(provider.currentStudent?.id, equals(student.id));
        await provider.logout();
      },
    );
  });

  group('LoginScreen & Student Portal Widget Tests', () {
    testWidgets('App opens on Login Screen by default upon launch', (
      tester,
    ) async {
      await tester.pumpWidget(const MySchoolApp());
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets(
      'Android LoginScreen shows ONLY Student & Parent login with NO staff tab or roles',
      (tester) async {
        final provider = AppStateProvider();

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: provider,
            child: const MaterialApp(home: LoginScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Staff tab & direct preview must NOT exist on Android
        expect(find.text('शिक्षक व कर्मचारी'), findsNothing);
        expect(find.text('प्रणालीमध्ये प्रवेश करा (Sign In)'), findsNothing);
        expect(
          find.text('विद्यार्थी व पालक पोर्टल (थेट पूर्वावलोकन) 📱'),
          findsNothing,
        );

        // Student login form is directly visible
        expect(find.text('विद्यार्थी व पालक लॉगिन'), findsOneWidget);
        expect(
          find.text('जनरल रजिस्टर नंबर (GR No.) / सरल आयडी'),
          findsOneWidget,
        );
        final studentIdField = tester.widget<TextField>(find.byType(TextField).first);
        expect(studentIdField.enableSuggestions, isFalse);
        expect(studentIdField.autocorrect, isFalse);
        expect(studentIdField.enableIMEPersonalizedLearning, isFalse);
        expect(studentIdField.autofillHints, isNull);
        expect(find.textContaining('780, 101'), findsNothing);
        expect(
          find.text('आपला GR नंबर किंवा सरल आयडी प्रविष्ट करा'),
          findsOneWidget,
        );
        expect(
          find.text('पासवर्ड किंवा जन्मतारीख (Password / DOB)'),
          findsOneWidget,
        );
        expect(
          find.textContaining('विद्यार्थी पोर्टलमध्ये प्रवेश करा'),
          findsOneWidget,
        );

        // Zero staff roles displayed
        expect(find.text('भूमिका निवडा (Select Login Role):'), findsNothing);
        expect(find.text('Vargshikshak (वर्गशिक्षक)'), findsNothing);
        expect(find.text('Mukhyadhyapak (मुख्याध्यापक)'), findsNothing);
        expect(find.text('Shipai (शिपाई)'), findsNothing);
        expect(find.text('Admin (प्रशासक)'), findsNothing);
        expect(find.text('Superadmin (सुपर ॲडमीन)'), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );

    testWidgets(
      'Windows LoginScreen shows ONLY Teacher & Staff login with NO student login',
      (tester) async {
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
        await tester.pump(const Duration(milliseconds: 300));

        // Student tab, student form, and direct preview must NOT exist on Windows
        expect(find.text('विद्यार्थी व पालक'), findsNothing);
        expect(find.text('विद्यार्थी व पालक लॉगिन'), findsNothing);
        expect(
          find.text('जनरल रजिस्टर नंबर (GR No.) / सरल आयडी'),
          findsNothing,
        );
        expect(
          find.text('विद्यार्थी व पालक पोर्टल (थेट पूर्वावलोकन) 📱'),
          findsNothing,
        );

        // Teacher & Staff login form is directly visible
        expect(find.text('प्रणालीमध्ये प्रवेश करा (Sign In)'), findsOneWidget);
        expect(find.text('वापरकर्ता नाव (Username / Login ID)'), findsOneWidget);
        expect(find.text('लॉगिन करा (Sign In)'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
      'StudentParentPortalScreen locks student switching when student is logged in',
      (tester) async {
        tester.binding.window.physicalSizeTestValue = const Size(800, 1200);
        tester.binding.window.devicePixelRatioTestValue = 1.0;
        addTearDown(tester.binding.window.clearPhysicalSizeTestValue);

        final provider = AppStateProvider();
        await tester.pump(const Duration(milliseconds: 100));
        final student = provider.students.first;

        // Log in as student
        await provider.loginStudent(student.grNo, '123');

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: provider,
            child: const MaterialApp(home: StudentParentPortalScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        // The "विद्यार्थी बदला" switcher button MUST NOT be present
        expect(find.text('विद्यार्थी बदला'), findsNothing);

        // Locked individual account badge must be shown
        expect(find.textContaining('वैयक्तिक खाते'), findsWidgets);
      },
    );
  });
}
