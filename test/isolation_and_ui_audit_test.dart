import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myschool/data/local/curriculum_repository.dart';
import 'package:myschool/data/models/homework_model.dart';
import 'package:myschool/data/models/online_exam_model.dart';
import 'package:myschool/data/models/student_model.dart';
import 'package:myschool/data/models/user_model.dart';
import 'package:myschool/providers/app_state_provider.dart';
import 'package:myschool/screens/admin_registers/inward_outward_health_screen.dart';
import 'package:myschool/screens/auth/login_screen.dart';
import 'package:myschool/screens/dashboard/dashboard_screen.dart';
import 'package:myschool/screens/dead_stock/dead_stock_screen.dart';
import 'package:myschool/screens/entitlements/free_entitlements_screen.dart';
import 'package:myschool/screens/evaluation/attendance_screen.dart';
import 'package:myschool/screens/evaluation/descriptive_notes_screen.dart';
import 'package:myschool/screens/evaluation/marks_entry_screen.dart';
import 'package:myschool/screens/library/library_screen.dart';
import 'package:myschool/screens/mdm/mdm_management_screen.dart';
import 'package:myschool/screens/portal/chapter_detail_screen.dart';
import 'package:myschool/screens/portal/ebook_viewer_screen.dart';
import 'package:myschool/screens/portal/ebooks_library_screen.dart';
import 'package:myschool/screens/portal/exam_player_screen.dart';
import 'package:myschool/screens/portal/student_parent_portal_screen.dart';
import 'package:myschool/screens/reports/monthly_attendance_abstract_screen.dart';
import 'package:myschool/screens/reports/progress_card_screen.dart';
import 'package:myschool/screens/reports/result_gazette_screen.dart';
import 'package:myschool/screens/reports/statistics_screen.dart';
import 'package:myschool/screens/smc/smc_management_screen.dart';
import 'package:myschool/screens/students/student_form_screen.dart';
import 'package:myschool/screens/students/student_id_cards_screen.dart';
import 'package:myschool/screens/students/students_list_screen.dart';
import 'package:myschool/screens/teachers/teacher_service_screen.dart';
import 'package:myschool/screens/tools/saral_udise_sync_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Strict Per-User & Per-Student Data Isolation Tests', () {
    test('Logged-in student sees ONLY their own data and cannot read or mutate other students', () async {
      final provider = AppStateProvider();
      await Future.delayed(const Duration(milliseconds: 100));

      final s1 = StudentModel(
        id: 'stu_iso_s1',
        schoolId: provider.school.id,
        academicYearId: provider.currentYear.id,
        standard: 1,
        division: '1',
        grNo: '9701',
        rollNoSem1: 11,
        studentNameMr: 'विद्यार्थी एक',
        studentNameEn: 'Student One',
        motherName: 'आई एक',
        gender: 'M',
        dateOfBirth: DateTime(2018, 6, 1),
      );
      final s2 = StudentModel(
        id: 'stu_iso_s2',
        schoolId: provider.school.id,
        academicYearId: provider.currentYear.id,
        standard: 1,
        division: '1',
        grNo: '9702',
        rollNoSem1: 12,
        studentNameMr: 'विद्यार्थी दोन',
        studentNameEn: 'Student Two',
        motherName: 'आई दोन',
        gender: 'F',
        dateOfBirth: DateTime(2018, 7, 1),
      );
      await provider.addOrUpdateStudent(s1, switchToStudentClass: false);
      await provider.addOrUpdateStudent(s2, switchToStudentClass: false);

      // Seed an exam result and homework for verification
      final hw = HomeworkModel(
        id: 'hw_iso_test',
        schoolId: provider.school.id,
        academicYearId: provider.currentYear.id,
        standard: s2.standard,
        division: s2.division,
        subjectCode: 'mar_1',
        subjectName: 'मराठी',
        title: 'Isolation Homework',
        description: 'Desc',
        assignedDate: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      await provider.addHomework(hw);

      final resS2 = ExamResultModel(
        id: 'res_iso_s2',
        examId: 'exam_iso_1',
        examTitle: 'Test',
        studentId: s2.id,
        studentName: s2.studentNameMr,
        standard: s2.standard,
        division: s2.division,
        score: 8,
        totalMarks: 10,
        percentage: 80.0,
        grade: 'A2',
        isPassed: true,
        submittedAt: DateTime.now(),
        userAnswers: const {0: 0},
      );
      await provider.submitExamResult(resS2);

      // Ensure s2 has an evaluation and attendance record
      provider.getOrCreateEvaluation(s2.id, 1, 'mar_1');
      provider.getOrCreateAttendance(s2.id);
      provider.getOrCreateDescriptiveNote(s2.id, 1);

      // Login strictly as student s1
      final loginRes = await provider.loginStudent(s1.grNo, '123');
      expect(loginRes['success'], isTrue);
      expect(provider.currentStudent?.id, equals(s1.id));

      // Strict scoping checks
      expect(provider.accessibleStudents.map((s) => s.id).toList(), equals([s1.id]));
      expect(provider.getCurrentYearStudents(scoped: true).map((s) => s.id).toList(), equals([s1.id]));
      expect(provider.filteredStudents.map((s) => s.id).toList(), equals([s1.id]));
      expect(provider.canEditStudentRecord(s1.standard, s1.division), isFalse);
      expect(provider.canEditStudentRecord(s2.standard, s2.division), isFalse);

      // Read-only lookups for s2 MUST return null / empty
      expect(provider.findEvaluation(s2.id, 1, 'mar_1'), isNull);
      expect(provider.findAttendance(s2.id), isNull);
      expect(provider.findDescriptiveNote(s2.id, 1), isNull);
      expect(provider.getHomeworkForStudent(s2), isEmpty);
      expect(provider.getStudentExamResults(s2.id), isEmpty);
      expect(provider.getStudentAttendanceSummary(s2)['totalAttendedDays'], equals(0));
      expect(provider.getResultsForExam('exam_iso_1'), isEmpty);

      // Cross-student mutation must be ignored
      await provider.toggleHomeworkStatus('hw_iso_test', s2.id);
      final afterHw = provider.homeworkList.firstWhere((h) => h.id == 'hw_iso_test');
      expect(afterHw.isCompletedBy(s2.id), isFalse);

      await provider.submitExamResult(
        ExamResultModel(
          id: 'res_forged_s2',
          examId: 'exam_iso_2',
          examTitle: 'Forged',
          studentId: s2.id,
          studentName: s2.studentNameMr,
          standard: s2.standard,
          division: s2.division,
          score: 10,
          totalMarks: 10,
          percentage: 100.0,
          grade: 'A1',
          isPassed: true,
          submittedAt: DateTime.now(),
          userAnswers: const {0: 0},
        ),
      );
      expect(provider.examResults.any((r) => r.id == 'res_forged_s2'), isFalse);
    });

    test('Restricted teacher and peon roles enforce strict class and write isolation', () async {
      final provider = AppStateProvider();
      await Future.delayed(const Duration(milliseconds: 100));

      // Ensure a Class 2 student exists under admin context before switching to teacher1
      expect(await provider.login('admin', 'admin'), isTrue);
      var class2Student = provider.students.where((s) => s.standard == 2).firstOrNull;
      if (class2Student == null) {
        class2Student = StudentModel(
          id: 'stu_cls2_iso_1',
          schoolId: provider.school.id,
          academicYearId: provider.currentYear.id,
          standard: 2,
          division: '1',
          grNo: '8802',
          rollNoSem1: 1,
          studentNameMr: 'इयत्ता दुसरी विद्यार्थी',
          studentNameEn: 'Class Two Student',
          motherName: 'आई',
          gender: 'M',
          dateOfBirth: DateTime(2017, 5, 5),
        );
        await provider.addOrUpdateStudent(class2Student, switchToStudentClass: false);
      }

      // Login as teacher1 (allocated only Class 1 Div 1)
      expect(await provider.login('teacher1', '123'), isTrue);
      expect(provider.canEditStudentRecord(1, '1'), isTrue);
      expect(provider.canEditStudentRecord(2, '1'), isFalse);
      expect(
        provider.accessibleStudents.every((s) => s.standard == 1 && s.division == '1'),
        isTrue,
      );
      expect(provider.findAttendance(class2Student.id), isNull);
      expect(provider.getStudentAttendanceSummary(class2Student)['totalAttendedDays'], equals(0));

      // Provision and log in as Peon
      await provider.login('admin', 'admin');
      await provider.saveUser(
        UserModel(
          id: 'usr_peon_iso',
          name: 'Peon User',
          username: 'peon_iso',
          password: '123',
          role: 'peon',
        ),
      );
      expect(await provider.login('peon_iso', '123'), isTrue);
      expect(provider.accessibleStudents, isEmpty);
      expect(provider.filteredStudents, isEmpty);
      expect(provider.canEditStudentRecord(1, '1'), isFalse);
      expect(provider.findAttendance(class2Student.id), isNull);
      expect(provider.getHomeworkForStudent(class2Student), isEmpty);
    });
  });

  group('Screen Isolation & Calculation Audits', () {
    testWidgets('Student login shows ONLY own record across portal, attendance, progress card, ID cards and blocks staff screens', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final provider = AppStateProvider();
      await tester.pump(const Duration(milliseconds: 100));

      final students = provider.getCurrentYearStudents(scoped: false);
      final s1 = students[0];
      final s2 = students[1];
      await provider.loginStudent(s1.grNo, '123');

      Future<void> pumpMobileScreen(Widget screen) async {
        await tester.pumpWidget(
          ChangeNotifierProvider<AppStateProvider>.value(
            value: provider,
            child: MaterialApp(home: screen),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'No overflow or error expected on ${screen.runtimeType} at 360x780',
        );
      }

      // Portal shows s1, locks switching, hides s2
      await pumpMobileScreen(const StudentParentPortalScreen());
      expect(find.textContaining(s1.studentNameMr), findsWidgets);
      expect(find.text('विद्यार्थी बदला'), findsNothing);

      // Attendance screen shows s1 read-only, hides s2
      await pumpMobileScreen(const AttendanceScreen());
      expect(find.textContaining(s1.studentNameMr), findsWidgets);
      expect(find.text(s2.studentNameMr), findsNothing);

      // Progress card shows only s1
      await pumpMobileScreen(const ProgressCardScreen());
      expect(find.textContaining(s1.studentNameMr), findsWidgets);
      expect(find.text(s2.studentNameMr), findsNothing);

      // ID cards show only s1
      await pumpMobileScreen(const StudentIdCardsScreen());
      expect(find.textContaining(s1.studentNameMr), findsWidgets);
      expect(find.text(s2.studentNameMr), findsNothing);

      // Staff/Admin screens block student access without leaking data
      for (final screen in const [
        StudentsListScreen(),
        MarksEntryScreen(),
        DescriptiveNotesScreen(),
        ResultGazetteScreen(),
        StatisticsScreen(),
        MonthlyAttendanceAbstractScreen(),
        MdmManagementScreen(),
        SmcManagementScreen(),
        DeadStockScreen(),
        LibraryScreen(),
        TeacherServiceScreen(),
        InwardOutwardHealthScreen(),
        FreeEntitlementsScreen(),
        SaralUdiseSyncScreen(),
      ]) {
        await pumpMobileScreen(screen);
        expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      }
    });

    testWidgets('Key screens render without overflow on mobile (360x780) and show accurate gender counts', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final provider = AppStateProvider();
      await tester.pump(const Duration(milliseconds: 100));

      for (final screen in [
        const LoginScreen(),
        DashboardScreen(onNavigate: (_) {}),
        const StudentsListScreen(),
        const StudentFormScreen(),
        const AttendanceScreen(),
        const DescriptiveNotesScreen(),
        const MdmManagementScreen(),
        const SmcManagementScreen(),
        const DeadStockScreen(),
        const LibraryScreen(),
        const TeacherServiceScreen(),
        const InwardOutwardHealthScreen(),
        const FreeEntitlementsScreen(),
        const SaralUdiseSyncScreen(),
      ]) {
        await tester.pumpWidget(
          ChangeNotifierProvider<AppStateProvider>.value(
            value: provider,
            child: MaterialApp(home: screen),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'No overflow or error expected on ${screen.runtimeType} at 360x780',
        );
      }

      // On SaralUdiseSyncScreen (last pumped), verify boys/girls counts aren't stuck at 0 when seeded students have M/F genders
      final activeStudents = provider.getCurrentYearStudents(scoped: true).where((s) => !s.isLeftSchool).toList();
      final boysCount = activeStudents.where((s) => s.gender == 'M').length;
      final girlsCount = activeStudents.where((s) => s.gender == 'F').length;
      if (boysCount > 0) {
        expect(find.text('$boysCount'), findsWidgets);
      }
      if (girlsCount > 0) {
        expect(find.text('$girlsCount'), findsWidgets);
      }
    });

    test('Editing a student via StudentModel copy/save preserves bank, LC, and password fields', () async {
      final provider = AppStateProvider();
      await Future.delayed(const Duration(milliseconds: 100));
      final orig = StudentModel(
        id: 'stu_preserve_1',
        schoolId: provider.school.id,
        academicYearId: provider.currentYear.id,
        standard: 1,
        division: '1',
        grNo: '9911',
        rollNoSem1: 1,
        studentNameMr: 'चाचणी विद्यार्थी',
        studentNameEn: 'Test Student',
        motherName: 'आई',
        gender: 'F',
        dateOfBirth: DateTime(2018, 5, 5),
        bankAccNo: 'BANK123456',
        ifscCode: 'SBIN0001234',
        studentPassword: 'customPin99',
        isPromoted: true,
      );
      await provider.addOrUpdateStudent(orig);
      final saved = provider.students.firstWhere((s) => s.id == 'stu_preserve_1');
      expect(saved.bankAccNo, equals('BANK123456'));
      expect(saved.ifscCode, equals('SBIN0001234'));
      expect(saved.studentPassword, equals('customPin99'));
      expect(saved.isPromoted, isTrue);
    });

    testWidgets(
      'EbooksLibraryScreen removes eBalbharti portal button and locks logged-in student to own class only',
      (tester) async {
        tester.view.physicalSize = const Size(420, 860);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final provider = AppStateProvider();
        await tester.pump(const Duration(milliseconds: 100));

        final std3Student = StudentModel(
          id: 'stu_std3_lock',
          schoolId: provider.school.id,
          academicYearId: provider.currentYear.id,
          standard: 3,
          division: '1',
          grNo: '9303',
          rollNoSem1: 4,
          studentNameMr: 'तिसरी विद्यार्थी',
          studentNameEn: 'Std Three Student',
          motherName: 'आई',
          gender: 'M',
          dateOfBirth: DateTime(2016, 4, 15),
        );
        await provider.addOrUpdateStudent(
          std3Student,
          switchToStudentClass: false,
        );

        final loginRes = await provider.loginStudent(std3Student.grNo, '123');
        expect(loginRes['success'], isTrue);
        expect(provider.currentStudent?.standard, equals(3));

        // 1. EbooksLibraryScreen: no eBalbharati portal button and no other class chips
        await tester.pumpWidget(
          ChangeNotifierProvider<AppStateProvider>.value(
            value: provider,
            child: const MaterialApp(home: EbooksLibraryScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('ई-बालभारती पोर्टल'), findsNothing);
        expect(find.textContaining('eBalbharati Portal'), findsNothing);
        expect(find.byIcon(Icons.public), findsNothing);

        expect(find.byKey(const Key('locked_student_class_badge')), findsOneWidget);
        expect(find.text('इयत्ता ३ री'), findsWidgets);
        for (final otherChip in [
          'इयत्ता १ ली',
          'इयत्ता २ री',
          'इयत्ता ४ थी',
          'इयत्ता ५ वी',
          'इयत्ता ६ वी',
          'इयत्ता ७ वी',
        ]) {
          expect(find.text(otherChip), findsNothing);
        }

        // Only Class 3 subjects appear; Class 6/7 subjects must not appear
        expect(find.textContaining('मराठी बालभारती इयत्ता तिसरी'), findsWidgets);
        expect(find.textContaining('सामान्य विज्ञान'), findsNothing);

        // 2. StudentParentPortalScreen E-Learning tab also locks student to Std 3 only
        await tester.pumpWidget(
          ChangeNotifierProvider<AppStateProvider>.value(
            value: provider,
            child: const MaterialApp(home: StudentParentPortalScreen()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('ई-लर्निंग'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('locked_student_class_badge')), findsOneWidget);
        expect(find.text('इयत्ता १ ली'), findsNothing);
        expect(find.text('इयत्ता ७ वी'), findsNothing);

        // 3. Direct access to another standard's EbookViewerScreen, ChapterDetailScreen, or ExamPlayerScreen is blocked
        final std7Subject = CurriculumRepository.getSubjectsForStandard(7).first;
        await tester.pumpWidget(
          ChangeNotifierProvider<AppStateProvider>.value(
            value: provider,
            child: MaterialApp(home: EbookViewerScreen(subject: std7Subject)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.lock_outline), findsOneWidget);

        await tester.pumpWidget(
          ChangeNotifierProvider<AppStateProvider>.value(
            value: provider,
            child: MaterialApp(
              home: ChapterDetailScreen(
                subject: std7Subject,
                chapter: std7Subject.chapters.first,
                student: std3Student,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.lock_outline), findsOneWidget);

        final std7Exam = OnlineExamModel(
          id: 'exam_std7_blocked',
          standard: 7,
          subjectCode: 'sci_7',
          subjectName: 'सामान्य विज्ञान',
          title: 'Std 7 Exam',
          description: 'Blocked for Std 3 student',
          durationMinutes: 5,
          questions: [
            ExamQuestionModel(
              id: 'q1',
              question: 'Q1',
              options: const ['A', 'B'],
              correctOptionIndex: 0,
            ),
          ],
        );
        await tester.pumpWidget(
          ChangeNotifierProvider<AppStateProvider>.value(
            value: provider,
            child: MaterialApp(
              home: ExamPlayerScreen(exam: std7Exam, student: std3Student),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.lock_outline), findsOneWidget);
        expect(find.text('Q1'), findsNothing);

        await tester.pumpWidget(const SizedBox());
      },
    );
  });
}
