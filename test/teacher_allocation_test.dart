import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myschool/data/models/user_model.dart';
import 'package:myschool/providers/app_state_provider.dart';
import 'package:myschool/screens/auth/login_screen.dart';
import 'package:myschool/screens/users/teacher_allocation_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  test('UserModel & ClassAllocationModel roundtrip test', () {
    final user = UserModel(
      id: 'test_user_1',
      name: 'श्री. संतोष गायकवाड',
      username: 'teacher1',
      password: '123',
      role: 'teacher',
      mobile: '9876543211',
      allocatedClasses: [
        ClassAllocationModel(standard: 1, division: '1'),
        ClassAllocationModel(standard: 3, division: '2'),
      ],
    );

    expect(user.isAdmin, isFalse);
    expect(user.isTeacher, isTrue);
    expect(user.allocatedStandards, equals([1, 3]));
    expect(user.getAllocatedDivisionsFor(1), equals(['1']));
    expect(user.getAllocatedDivisionsFor(3), equals(['2']));
    expect(user.hasAccessTo(1, '1'), isTrue);
    expect(user.hasAccessTo(2, '1'), isFalse);

    final json = user.toJson();
    final parsed = UserModel.fromJson(json);
    expect(parsed.id, equals(user.id));
    expect(parsed.username, equals(user.username));
    expect(parsed.allocatedClasses.length, equals(2));
    expect(parsed.allocatedStandards, equals([1, 3]));
  });

  test('AppStateProvider login & class restriction test', () async {
    final state = AppStateProvider();
    await Future.delayed(const Duration(milliseconds: 100));

    // Initially logged in or default admin
    final adminSuccess = await state.login('admin', 'admin');
    expect(adminSuccess, isTrue);
    expect(state.isLoggedIn, isTrue);
    expect(state.currentUser!.isAdmin, isTrue);
    expect(state.availableStandards, equals([1, 2, 3, 4, 5, 6, 7, 8]));

    // Login as teacher1 (allocated Class 1)
    final teacher1Success = await state.login('teacher1', '123');
    expect(teacher1Success, isTrue);
    expect(state.currentUser!.isTeacher, isTrue);
    expect(state.availableStandards, equals([1]));
    expect(state.availableDivisions, equals(['1']));
    expect(state.selectedStd, equals(1));

    // Login as teacher2 (allocated Class 2 & 3)
    final teacher2Success = await state.login('teacher2', '123');
    expect(teacher2Success, isTrue);
    expect(state.currentUser!.isTeacher, isTrue);
    expect(state.availableStandards, equals([2, 3]));
    expect(state.selectedStd, isIn([2, 3]));

    // Login as isecure / Sagar@1998 (Master Superadmin)
    final isecureSuccess = await state.login('isecure', 'Sagar@1998');
    expect(isecureSuccess, isTrue);
    expect(state.currentUser!.isSuperAdmin, isTrue);
    expect(state.currentUser!.isAdmin, isTrue);
    expect(state.availableStandards, equals([1, 2, 3, 4, 5, 6, 7, 8]));

    // Login as superadmin / Sagar@1998
    final superadminSuccess = await state.login('superadmin', 'Sagar@1998');
    expect(superadminSuccess, isTrue);
    expect(state.currentUser!.isSuperAdmin, isTrue);

    // Login as superadmin / 123 (fallback)
    final superadminFallback = await state.login('superadmin', '123');
    expect(superadminFallback, isTrue);
    expect(state.currentUser!.isSuperAdmin, isTrue);

    // Verify isecure cannot be deleted or modified
    final initialUsersCount = state.users.length;
    await state.deleteUser('usr_isecure');
    expect(state.users.any((u) => u.username == 'isecure'), isTrue);
    expect(state.users.length, equals(initialUsersCount));

    // Attempt to corrupt or modify isecure
    final isecureUser = state.users.firstWhere((u) => u.username == 'isecure');
    expect(isecureUser.isMasterProtected, isTrue);
    await state.saveUser(UserModel(
      id: 'usr_isecure',
      name: 'Hacked Name',
      username: 'isecure',
      password: 'wrong_password',
      role: 'peon',
    ));
    // Verify isecure remains untouched
    final rechecked = state.users.firstWhere((u) => u.username == 'isecure');
    expect(rechecked.password, equals('Sagar@1998'));
    expect(rechecked.role, equals(AppRole.superadmin));

    // Logout
    await state.logout();
    expect(state.isLoggedIn, isFalse);
    expect(state.currentUser, isNull);
  });

  testWidgets('LoginScreen and TeacherAllocationScreen widget tests', (tester) async {
    tester.binding.window.physicalSizeTestValue = const Size(1920, 1080);
    tester.binding.window.devicePixelRatioTestValue = 1.0;
    addTearDown(tester.binding.window.clearPhysicalSizeTestValue);

    final provider = AppStateProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('प्रणालीमध्ये प्रवेश करा (Sign In)'), findsOneWidget);

    // Test TeacherAllocationScreen
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: TeacherAllocationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TeacherAllocationScreen), findsOneWidget);
    expect(find.text('शिक्षक नोंदणी व वर्ग वाटप (Teacher & Class Allocation)'), findsOneWidget);
    expect(find.text('संरक्षित (अपरिवर्तनीय)'), findsWidgets);
    expect(find.text('मास्टर संरक्षित'), findsWidgets);

    // Tap first edit button to open Teacher Edit Dialog
    final editButtons = find.byIcon(Icons.edit_outlined);
    expect(editButtons, findsWidgets);
    await tester.ensureVisible(editButtons.first);
    await tester.pumpAndSettle();
    await tester.tap(editButtons.first);
    await tester.pumpAndSettle();

    expect(find.text('शिक्षक माहिती व वर्ग वाटप संपादन'), findsOneWidget);
    expect(find.text('१. शिक्षकाचे प्राथमिक तपशील:'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);

    // Close dialog
    await tester.tap(find.text('रद्द करा'));
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 4));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('LoginScreen logs users directly into assigned role without role selection', (tester) async {
    tester.binding.window.physicalSizeTestValue = const Size(1920, 1080);
    tester.binding.window.devicePixelRatioTestValue = 1.0;
    addTearDown(tester.binding.window.clearPhysicalSizeTestValue);

    final provider = AppStateProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final textFields = find.byType(TextFormField);
    expect(textFields, findsNWidgets(2));

    // Username field must not show hint or keyboard/autofill suggestions
    final usernameField = tester.widget<TextField>(find.byType(TextField).first);
    expect(usernameField.enableSuggestions, isFalse);
    expect(usernameField.autocorrect, isFalse);
    expect(usernameField.enableIMEPersonalizedLearning, isFalse);
    expect(usernameField.autofillHints, isNull);
    expect(find.textContaining('isecure, superadmin'), findsNothing);
    expect(find.text('आपले वापरकर्ता नाव प्रविष्ट करा'), findsOneWidget);

    // Role selector should never appear before or after typing credentials
    expect(find.byType(AnimatedCrossFade), findsNothing);
    expect(find.text('भूमिका निवडा (Select Login Role):'), findsNothing);

    await tester.enterText(textFields.at(0), 'teacher1');
    await tester.pump();
    await tester.enterText(textFields.at(1), '123');
    await tester.pumpAndSettle();

    expect(find.byType(AnimatedCrossFade), findsNothing);
    expect(find.text('भूमिका निवडा (Select Login Role):'), findsNothing);
    expect(find.text('Vargshikshak (वर्गशिक्षक)'), findsNothing);
    expect(find.text('Mukhyadhyapak (मुख्याध्यापक)'), findsNothing);
    expect(find.text('Shipai (शिपाई)'), findsNothing);
    expect(find.text('Admin (प्रशासक)'), findsNothing);
    expect(find.text('Superadmin (सुपर ॲडमीन)'), findsNothing);

    // Log in as teacher1 -> automatically enters as Teacher with assigned class rights
    await tester.tap(find.text('लॉगिन करा (Sign In)'));
    await tester.pumpAndSettle();
    expect(provider.isLoggedIn, isTrue);
    expect(provider.currentUser?.username, equals('teacher1'));
    expect(provider.currentUser?.isTeacher, isTrue);
    expect(provider.currentUser?.isAdmin, isFalse);
    expect(provider.availableStandards, equals([1]));
    expect(provider.availableDivisions, equals(['1']));

    // Log out and log in as admin -> automatically enters as Admin with all classes
    await provider.logout();
    await tester.pumpAndSettle();
    await tester.enterText(textFields.at(0), 'admin');
    await tester.enterText(textFields.at(1), 'admin');
    await tester.tap(find.text('लॉगिन करा (Sign In)'));
    await tester.pumpAndSettle();
    expect(provider.isLoggedIn, isTrue);
    expect(provider.currentUser?.username, equals('admin'));
    expect(provider.currentUser?.isAdmin, isTrue);
    expect(provider.availableStandards, equals([1, 2, 3, 4, 5, 6, 7, 8]));

    // Provision role accounts and verify each signs directly into its configured role
    await provider.saveUser(UserModel(
      id: 'usr_test_hm',
      name: 'Test HM',
      username: 'hm_test',
      password: '123',
      role: 'headmaster',
    ));
    await provider.saveUser(UserModel(
      id: 'usr_test_peon',
      name: 'Test Peon',
      username: 'peon_test',
      password: '123',
      role: 'peon',
    ));
    await provider.saveUser(UserModel(
      id: 'usr_test_student',
      name: 'Test Student',
      username: 'stud_test',
      password: '123',
      role: 'student',
    ));

    await provider.logout();
    await tester.pumpAndSettle();
    await tester.enterText(textFields.at(0), 'peon_test');
    await tester.enterText(textFields.at(1), '123');
    await tester.tap(find.text('लॉगिन करा (Sign In)'));
    await tester.pumpAndSettle();
    expect(provider.isLoggedIn, isTrue);
    expect(provider.currentUser?.isPeon, isTrue);
    expect(provider.currentUser?.isAdmin, isFalse);

    await provider.logout();
    await tester.pumpAndSettle();
    await tester.enterText(textFields.at(0), 'hm_test');
    await tester.enterText(textFields.at(1), '123');
    await tester.tap(find.text('लॉगिन करा (Sign In)'));
    await tester.pumpAndSettle();
    expect(provider.isLoggedIn, isTrue);
    expect(provider.currentUser?.isHeadmaster, isTrue);
    expect(provider.currentUser?.isAdmin, isTrue);

    // Student credentials on Windows are blocked even without a role selector
    await provider.logout();
    await tester.pumpAndSettle();
    await tester.enterText(textFields.at(0), 'stud_test');
    await tester.enterText(textFields.at(1), '123');
    await tester.tap(find.text('लॉगिन करा (Sign In)'));
    await tester.pumpAndSettle();
    expect(provider.isLoggedIn, isFalse);
    expect(
      find.text('विद्यार्थी लॉगिन फक्त Android ॲपवर उपलब्ध आहे. कृपया शिक्षक किंवा कर्मचारी खाते वापरा.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('TeacherAllocationScreen dialog renders cleanly with zero overflow on narrow screen', (tester) async {
    tester.binding.window.physicalSizeTestValue = const Size(700, 550);
    tester.binding.window.devicePixelRatioTestValue = 1.0;
    addTearDown(tester.binding.window.clearPhysicalSizeTestValue);

    final provider = AppStateProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: TeacherAllocationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap first edit button to open Teacher Edit Dialog
    final editButtons = find.byIcon(Icons.edit_outlined);
    expect(editButtons, findsWidgets);
    await tester.ensureVisible(editButtons.first);
    await tester.pumpAndSettle();
    await tester.tap(editButtons.first);
    await tester.pumpAndSettle();

    expect(find.text('शिक्षक माहिती व वर्ग वाटप संपादन'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);

    // Close dialog cleanly
    await tester.tap(find.text('रद्द करा'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
  });
}
