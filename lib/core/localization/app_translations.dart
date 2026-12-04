import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';

class AppTranslations {
  static const String marathi = 'mr';
  static const String english = 'en';
  static const String hindi = 'hi';

  static const List<Map<String, String>> supportedLanguages = [
    {
      'code': marathi,
      'name': 'मराठी',
      'englishName': 'Marathi',
      'flag': '🚩',
    },
    {
      'code': english,
      'name': 'English',
      'englishName': 'English',
      'flag': '🇬🇧',
    },
    {
      'code': hindi,
      'name': 'हिंदी',
      'englishName': 'Hindi',
      'flag': '🇮🇳',
    },
  ];

  static String getLanguageName(String code) {
    switch (code) {
      case english:
        return 'English';
      case hindi:
        return 'हिंदी';
      case marathi:
      default:
        return 'मराठी';
    }
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    // App & Branding
    'app_title': {
      'mr': 'iSecure EduMaster CCE Pro - शाळा मूल्यांकन प्रणाली',
      'en': 'iSecure EduMaster CCE Pro - School Assessment System',
      'hi': 'iSecure EduMaster CCE Pro - स्कूल मूल्यांकन प्रणाली',
    },
    'app_short_title': {
      'mr': 'iSecure EduMaster',
      'en': 'iSecure EduMaster',
      'hi': 'iSecure EduMaster',
    },
    'motto': {
      'mr': '॥ शिक्षण हेच जीवन ॥',
      'en': 'Education is Life',
      'hi': '॥ शिक्षा ही जीवन है ॥',
    },

    // Navigation & Screen Titles
    'dashboard': {
      'mr': 'डॅशबोर्ड',
      'en': 'Dashboard',
      'hi': 'डैशबोर्ड',
    },
    'school_settings': {
      'mr': 'शाळा प्रोफाईल व सेटिंग्ज',
      'en': 'School Profile & Settings',
      'hi': 'स्कूल प्रोफाइल व सेटिंग्स',
    },
    'students_list': {
      'mr': 'विद्यार्थी यादी व नोंदणी',
      'en': 'Student List & Admission',
      'hi': 'छात्र सूची व प्रवेश',
    },
    'marks_entry': {
      'mr': 'गुण नोंद (आकारिक व संकलित)',
      'en': 'Marks Entry (FA & SA)',
      'hi': 'अंक प्रविष्टि (आकारिक व संकलित)',
    },
    'descriptive_notes': {
      'mr': 'वर्णनात्मक नोंदी व विशेष प्रगती',
      'en': 'Descriptive Notes & Progress',
      'hi': 'वर्णनात्मक टिप्पणियां व प्रगति',
    },
    'attendance': {
      'mr': 'मासिक उपस्थिती नोंद',
      'en': 'Monthly Attendance',
      'hi': 'मासिक उपस्थिति पंजी',
    },
    'progress_card': {
      'mr': 'प्रगती पुस्तक (Report Card)',
      'en': 'Progress Card (Report Card)',
      'hi': 'प्रगति पत्र (Report Card)',
    },
    'result_gazette': {
      'mr': 'एकत्रित निकाल गॅझेट',
      'en': 'Result Gazette Register',
      'hi': 'समेकित परिणाम राजपत्र',
    },
    'bonafide_certificate': {
      'mr': 'बोनाफाईड प्रमाणपत्र',
      'en': 'Bonafide Certificate',
      'hi': 'बोनाफाइड प्रमाण-पत्र',
    },
    'leaving_certificate': {
      'mr': 'शाळा सोडल्याचा दाखला (LC)',
      'en': 'Leaving Certificate (LC)',
      'hi': 'शाला त्याग प्रमाण-पत्र (LC)',
    },
    'general_register': {
      'mr': 'जनरल रजिस्टर (GR) उतारा',
      'en': 'General Register (GR) Extract',
      'hi': 'सामान्य रजिस्टर (GR) उद्धरण',
    },
    'yearly_class_students': {
      'mr': 'वर्गवार विद्यार्थी यादी',
      'en': 'Class-wise Student List',
      'hi': 'कक्षावार छात्र सूची',
    },
    'statistics': {
      'mr': 'शाळा सांख्यिकी व निकाल विश्लेषण',
      'en': 'School Statistics & Analytics',
      'hi': 'स्कूल सांख्यिकी व विश्लेषण',
    },
    'student_promotion': {
      'mr': 'विद्यार्थी वर्गोन्नती (Promotion)',
      'en': 'Student Promotion',
      'hi': 'छात्र पदोन्नति (Promotion)',
    },
    'teacher_allocation': {
      'mr': 'शिक्षक वाटप (Teacher Allocation)',
      'en': 'Teacher Allocation',
      'hi': 'शिक्षक आवंटन (Teacher Allocation)',
    },
    'student_portal': {
      'mr': 'विद्यार्थी व पालक पोर्टल 📱',
      'en': 'Student & Parent Portal 📱',
      'hi': 'छात्र व अभिभावक पोर्टल 📱',
    },
    'homework_exam_mgmt': {
      'mr': 'स्वाध्याय व परीक्षा व्यवस्थापन',
      'en': 'Homework & Exam Management',
      'hi': 'गृहकार्य व परीक्षा प्रबंधन',
    },
    'mdm_management': {
      'mr': 'शालेय पोषण आहार (PM POSHAN / MDM)',
      'en': 'Mid-Day Meal (PM POSHAN / MDM)',
      'hi': 'मध्याह्न भोजन (PM POSHAN / MDM)',
    },
    'free_entitlements': {
      'mr': 'मोफत पाठ्यपुस्तके व गणवेश वाटप',
      'en': 'Free Textbooks & Uniforms',
      'hi': 'मुफ्त पाठ्यपुस्तकें व गणवेश वितरण',
    },
    'monthly_attendance_abstract': {
      'mr': 'मासिक उपस्थिती गोषवारा (Form A & B)',
      'en': 'Monthly Attendance Abstract',
      'hi': 'मासिक उपस्थिति सार (Form A & B)',
    },
    'smc_management': {
      'mr': 'शाळा व्यवस्थापन समिती (SMC)',
      'en': 'School Management Committee (SMC)',
      'hi': 'विद्यालय प्रबंधन समिति (SMC)',
    },
    'dead_stock': {
      'mr': 'मृतसाठा नोंदवही (Dead Stock)',
      'en': 'Dead Stock Register',
      'hi': 'मृत भंडार पंजी (Dead Stock)',
    },
    'library': {
      'mr': 'शालेय ग्रंथालय नोंदवही (Library)',
      'en': 'School Library Register',
      'hi': 'शाला पुस्तकालय पंजी (Library)',
    },
    'teacher_service': {
      'mr': 'शिक्षक सेवा, रजा व हालचाल नोंद',
      'en': 'Teacher Leaves & Movement Register',
      'hi': 'शिक्षक अवकाश व संचलन पंजी',
    },
    'inward_outward_health': {
      'mr': 'शासकीय आवक-जावक व आरोग्य तपासणी',
      'en': 'Inward/Outward & Health Records',
      'hi': 'शासकीय आवक-जावक व स्वास्थ्य पंजी',
    },
    'student_id_cards': {
      'mr': 'विद्यार्थी ओळखपत्र (ID Cards)',
      'en': 'Student ID Cards',
      'hi': 'छात्र पहचान पत्र (ID Cards)',
    },
    'saral_udise_sync': {
      'mr': 'सरल / U-DISE+ डेटा सिंक',
      'en': 'SARAL / U-DISE+ Data Sync',
      'hi': 'सरल / U-DISE+ डेटा सिंक',
    },
    'ebooks_library': {
      'mr': 'ई-पुस्तके व अभ्यासक्रम (E-Books 📚)',
      'en': 'E-Books & Curriculum (📚)',
      'hi': 'ई-पुस्तकें व पाठ्यक्रम (E-Books 📚)',
    },

    // Bottom Navigation Bar Labels (Mobile)
    'nav_home': {
      'mr': 'डॅशबोर्ड',
      'en': 'Dashboard',
      'hi': 'डैशबोर्ड',
    },
    'nav_students': {
      'mr': 'विद्यार्थी',
      'en': 'Students',
      'hi': 'विद्यार्थी',
    },
    'nav_marks': {
      'mr': 'गुण नोंद',
      'en': 'Marks',
      'hi': 'अंक',
    },
    'nav_ebooks': {
      'mr': 'ई-पुस्तके',
      'en': 'E-Books',
      'hi': 'ई-पुस्तकें',
    },
    'nav_portal': {
      'mr': 'पोर्टल',
      'en': 'Portal',
      'hi': 'पोर्टल',
    },
    'nav_attendance': {
      'mr': 'उपस्थिती',
      'en': 'Attendance',
      'hi': 'उपस्थिति',
    },
    'nav_homework': {
      'mr': 'घरचा अभ्यास',
      'en': 'Homework',
      'hi': 'गृहकार्य',
    },
    'nav_exam': {
      'mr': 'ऑनलाइन परीक्षा',
      'en': 'Exams',
      'hi': 'परीक्षा',
    },
    'nav_elearning': {
      'mr': 'ई-लर्निंग',
      'en': 'E-Learning',
      'hi': 'ई-लर्निंग',
    },
    'nav_profile': {
      'mr': 'प्रोफाईल',
      'en': 'Profile',
      'hi': 'प्रोफाइल',
    },
    'nav_more': {
      'mr': 'सर्व मेनू',
      'en': 'All Menu',
      'hi': 'सभी मेनू',
    },

    // User Roles
    'role_superadmin': {
      'mr': 'सुपर ॲडमिन',
      'en': 'Super Admin',
      'hi': 'सुपर एडमिन',
    },
    'role_admin': {
      'mr': 'प्रशासक (Admin)',
      'en': 'Administrator (Admin)',
      'hi': 'प्रशासक (Admin)',
    },
    'role_headmaster': {
      'mr': 'मुख्याध्यापक',
      'en': 'Headmaster',
      'hi': 'प्रधानाध्यापक',
    },
    'role_teacher': {
      'mr': 'वर्गशिक्षक',
      'en': 'Class Teacher',
      'hi': 'कक्षाध्यापक',
    },
    'role_peon': {
      'mr': 'शिपाई (Office Staff)',
      'en': 'Office Staff (Peon)',
      'hi': 'कार्यालयीन कर्मचारी (चपरासी)',
    },
    'role_student': {
      'mr': 'विद्यार्थी / पालक',
      'en': 'Student / Parent',
      'hi': 'छात्र / अभिभावक',
    },

    // Common Actions & Buttons
    'save': {
      'mr': 'जतन करा (Save)',
      'en': 'Save',
      'hi': 'सहेजें (Save)',
    },
    'cancel': {
      'mr': 'रद्द करा (Cancel)',
      'en': 'Cancel',
      'hi': 'रद्द करें (Cancel)',
    },
    'edit': {
      'mr': 'बदला (Edit)',
      'en': 'Edit',
      'hi': 'संपादित करें (Edit)',
    },
    'delete': {
      'mr': 'हटवा (Delete)',
      'en': 'Delete',
      'hi': 'हटाएं (Delete)',
    },
    'search': {
      'mr': 'शोधा...',
      'en': 'Search...',
      'hi': 'खोजें...',
    },
    'filter': {
      'mr': 'फिल्टर',
      'en': 'Filter',
      'hi': 'फ़िल्टर',
    },
    'print': {
      'mr': 'प्रिंट काढा (Print)',
      'en': 'Print PDF',
      'hi': 'प्रिंट करें (Print)',
    },
    'download': {
      'mr': 'डाउनलोड करा',
      'en': 'Download',
      'hi': 'डाउनलोड करें',
    },
    'refresh': {
      'mr': 'रीफ्रेश करा',
      'en': 'Refresh',
      'hi': 'रिफ्रेश करें',
    },
    'login': {
      'mr': 'लॉगिन करा',
      'en': 'Login',
      'hi': 'लॉगिन करें',
    },
    'logout': {
      'mr': 'लॉगआउट (Sign Out)',
      'en': 'Sign Out',
      'hi': 'लॉगआउट (Sign Out)',
    },
    'logout_confirm_title': {
      'mr': 'लॉगआउटची खात्री करा',
      'en': 'Confirm Logout',
      'hi': 'लॉगआउट की पुष्टि करें',
    },
    'logout_confirm_message': {
      'mr': 'तुम्हाला चालू सत्रातून बाहेर पडायचे आहे का?',
      'en': 'Are you sure you want to sign out?',
      'hi': 'क्या आप वर्तमान सत्र से बाहर निकलना चाहते हैं?',
    },

    // Language Selection Modal
    'select_language': {
      'mr': 'भाषा निवडा (Select Language)',
      'en': 'Select Language',
      'hi': 'भाषा चुनें (Select Language)',
    },
    'choose_app_language': {
      'mr': 'तुमची पसंतीची ॲप भाषा निवडा:',
      'en': 'Choose your preferred application language:',
      'hi': 'अपनी पसंदीदा ऐप भाषा चुनें:',
    },
    'language_changed_toast': {
      'mr': 'भाषा मराठीमध्ये यशस्वीरित्या बदलली आहे!',
      'en': 'Language successfully changed to English!',
      'hi': 'भाषा सफलतापूर्वक हिंदी में बदली गई!',
    },
    'current_language_badge': {
      'mr': 'सध्या सक्रिय',
      'en': 'Currently Active',
      'hi': 'वर्तमान में सक्रिय',
    },

    // User Profile Dialog
    'user_profile': {
      'mr': 'वापरकर्ता प्रोफाईल व प्राधान्ये',
      'en': 'User Profile & Preferences',
      'hi': 'उपयोगकर्ता प्रोफाइल व प्राथमिकताएं',
    },
    'account_info': {
      'mr': 'खाते माहिती',
      'en': 'Account Details',
      'hi': 'खाता विवरण',
    },
    'role': {
      'mr': 'भूमिका / अधिकार',
      'en': 'Role & Permissions',
      'hi': 'भूमिका व अनुमतियां',
    },
    'username': {
      'mr': 'वापरकर्ता नाव (Username)',
      'en': 'Username',
      'hi': 'उपयोगकर्ता नाम (Username)',
    },
    'allocated_classes': {
      'mr': 'वाटप केलेले वर्ग',
      'en': 'Allocated Classes',
      'hi': 'आवंटित कक्षाएं',
    },
    'all_classes_access': {
      'mr': 'सर्व वर्ग (इ. १ ते ८) पूर्ण अधिकार',
      'en': 'Full Access to All Classes (Std 1 to 8)',
      'hi': 'सभी कक्षाओं (1 से 8) का पूर्ण अधिकार',
    },
    'school_details': {
      'mr': 'शाळा तपशील',
      'en': 'School Details',
      'hi': 'विद्यालय विवरण',
    },
    'udise_code': {
      'mr': 'U-DISE कोड',
      'en': 'U-DISE Code',
      'hi': 'U-DISE कोड',
    },
    'app_version': {
      'mr': 'ॲप व्हर्जन',
      'en': 'App Version',
      'hi': 'ऐप संस्करण',
    },

    // Filters (Class, Div, Semester)
    'standard': {
      'mr': 'इयत्ता',
      'en': 'Class',
      'hi': 'कक्षा',
    },
    'division': {
      'mr': 'तुकडी',
      'en': 'Division',
      'hi': 'वर्ग/तुकड़ी',
    },
    'semester': {
      'mr': 'सत्र',
      'en': 'Semester',
      'hi': 'सत्र',
    },
    'academic_year': {
      'mr': 'शैक्षणिक वर्ष',
      'en': 'Academic Year',
      'hi': 'शैक्षणिक वर्ष',
    },

    // Portal Specific
    'welcome_student': {
      'mr': 'सुस्वागतम',
      'en': 'Welcome',
      'hi': 'सुस्वागतम्',
    },
    'roll_no': {
      'mr': 'हजेरी क्र.',
      'en': 'Roll No.',
      'hi': 'अनुक्रमांक',
    },
    'gr_no': {
      'mr': 'जनरल रजि. क्र.',
      'en': 'G.R. No.',
      'hi': 'जी.आर. क्र.',
    },
    'switch_student': {
      'mr': 'विद्यार्थी बदला',
      'en': 'Switch Student',
      'hi': 'छात्र बदलें',
    },

    // Dashboard & Stats
    'stat_total_students': {
      'mr': 'एकूण विद्यार्थी संख्या',
      'en': 'Total Students',
      'hi': 'कुल छात्र संख्या',
    },
    'stat_class_students': {
      'mr': 'चालू वर्ग विद्यार्थी',
      'en': 'Current Class Students',
      'hi': 'वर्तमान कक्षा छात्र',
    },
    'stat_boys': {
      'mr': 'मुले (Boys)',
      'en': 'Boys',
      'hi': 'छात्र (Boys)',
    },
    'stat_girls': {
      'mr': 'मुली (Girls)',
      'en': 'Girls',
      'hi': 'छात्राएं (Girls)',
    },
    'stat_all_classes': {
      'mr': 'शाळेतील सर्व वर्ग',
      'en': 'All Classes in School',
      'hi': 'विद्यालय के सभी वर्ग',
    },
    'stat_current_class': {
      'mr': 'चालू वर्ग',
      'en': 'Current Class',
      'hi': 'वर्तमान कक्षा',
    },
    'stat_total_count': {
      'mr': 'एकूण संख्या',
      'en': 'Total Count',
      'hi': 'कुल संख्या',
    },
    'cce_workflow_title': {
      'mr': 'CCE मूल्यमापन कार्यप्रवाह (Work Flow)',
      'en': 'CCE Assessment Workflow',
      'hi': 'CCE मूल्यांकन कार्यप्रवाह',
    },
    'quick_actions_title': {
      'mr': 'महत्त्वाची कार्ये (Quick Actions)',
      'en': 'Quick Actions & Modules',
      'hi': 'महत्वपूर्ण कार्य (Quick Actions)',
    },
    'zp_registers_title': {
      'mr': 'जिल्हा परिषद शाळा वैधानिक नोंदवह्या',
      'en': 'ZP School Statutory Registers',
      'hi': 'जिला परिषद शाला वैधानिक पंजी',
    },
    'step_1_title': {
      'mr': 'पायाभूत माहिती व सेटिंग्ज',
      'en': 'Basic Info & Settings',
      'hi': 'मूलभूत जानकारी व सेटिंग्स',
    },
    'step_1_desc': {
      'mr': 'शाळा माहिती, विषय, भारांश, कामाचे दिवस',
      'en': 'School info, subjects, weights, working days',
      'hi': 'शाला जानकारी, विषय, भार व कार्य दिवस',
    },
    'step_2_title': {
      'mr': 'विद्यार्थी यादी नोंदणी',
      'en': 'Student Admission List',
      'hi': 'छात्र सूची व प्रवेश पंजी',
    },
    'step_2_desc': {
      'mr': 'दाखला क्र, जन्मतारीख, जात संवर्ग, आधार',
      'en': 'GR no, DOB, category, Aadhaar',
      'hi': 'दाखिला क्र, जन्मतिथि, जाति संवर्ग, आधार',
    },
    'step_3_title': {
      'mr': 'गुणनोंद व वर्णनात्मक नोंदी',
      'en': 'Marks & Remarks Entry',
      'hi': 'अंक व वर्णनात्मक प्रविष्टि',
    },
    'step_3_desc': {
      'mr': 'आकारिक-संकलित गुण, हजेरी, नोंदी',
      'en': 'FA-SA marks, attendance, remarks',
      'hi': 'आकारिक-संकलित अंक, उपस्थिति, टिप्पणियां',
    },
    'step_4_title': {
      'mr': 'प्रिंट प्रगतीपुस्तक व निकाल',
      'en': 'Print Report Cards & Results',
      'hi': 'प्रगति पत्र व परिणाम प्रिंट',
    },
    'step_4_desc': {
      'mr': 'सत्रांत निकालपत्रक, प्रगतीपुस्तक, गॅझेट',
      'en': 'Term results, report card, gazette',
      'hi': 'सत्रांत परीक्षा परिणाम, प्रगति पत्रक, राजपत्र',
    },
    'print_progress_card': {
      'mr': 'प्रगती पुस्तक प्रिंट करा',
      'en': 'Print Report Card',
      'hi': 'प्रगति पत्र प्रिंट करें',
    },
    'app_language_settings': {
      'mr': 'अ‍ॅप भाषा सेटिंग्ज (Language Settings)',
      'en': 'App Language Settings',
      'hi': 'ऐप भाषा सेटिंग्स (Language Settings)',
    },
    'app_language_desc': {
      'mr': 'सिस्टम व मेनूसाठी पसंतीची भाषा निवडा. हा बदल त्वरित सर्व पानांवर लागू होतो.',
      'en': 'Select preferred language for app and menus. Applies immediately across all screens.',
      'hi': 'सिस्टम व मेनू के लिए पसंदीदा भाषा चुनें। यह तुरंत सभी पृष्ठों पर लागू होगा।',
    },

    // School & Common Helpers
    'default_school_name': {
      'mr': 'जिल्हा परिषद प्राथमिक शाळा',
      'en': 'Zilla Parishad Primary School',
      'hi': 'जिला परिषद प्राथमिक विद्यालय',
    },
    'default_sanstha_name': {
      'mr': 'शालेय शिक्षण व क्रीडा विभाग, महाराष्ट्र शासन',
      'en': 'School Education & Sports Dept., Govt. of Maharashtra',
      'hi': 'स्कूल शिक्षा एवं क्रीड़ा विभाग, महाराष्ट्र शासन',
    },
    'academic_year_short': {
      'mr': 'सन {year}',
      'en': 'Year {year}',
      'hi': 'सत्र {year}',
    },
    'academic_year_prefix': {
      'mr': 'शैक्षणिक वर्ष: {year}',
      'en': 'Academic Year: {year}',
      'hi': 'शैक्षणिक सत्र: {year}',
    },
    'semester_short': {
      'mr': 'सत्र {sem}',
      'en': 'Sem {sem}',
      'hi': 'सत्र {sem}',
    },
    'std_short': {
      'mr': 'इ. {std}',
      'en': 'Std {std}',
      'hi': 'कक्षा {std}',
    },
    'div_short': {
      'mr': 'तुक. {div}',
      'en': 'Div {div}',
      'hi': 'वर्ग {div}',
    },
    'division_label': {
      'mr': 'तुकडी {div}',
      'en': 'Div {div}',
      'hi': 'वर्ग {div}',
    },
    'app_loading': {
      'mr': '॥ शिक्षण हेच जीवन ॥ • iSecure EduMaster CCE Pro',
      'en': 'Education is Life • iSecure EduMaster CCE Pro',
      'hi': '॥ शिक्षा ही जीवन है ॥ • iSecure EduMaster CCE Pro',
    },

    // Login Screen
    'login_key_capabilities': {
      'mr': 'प्रणालीची मुख्य वैशिष्ट्ये (Key Capabilities):',
      'en': 'Key Capabilities:',
      'hi': 'प्रणाली की मुख्य विशेषताएं:',
    },
    'cap_cce_title': {
      'mr': 'CCE 8.1 सर्वंकष मूल्यमापन',
      'en': 'CCE 8.1 Comprehensive Evaluation',
      'hi': 'CCE 8.1 सतत एवं समग्र मूल्यांकन',
    },
    'cap_cce_desc': {
      'mr': 'आकारिक व संकलित स्वयंचलित गुणनोंद व श्रेण्या',
      'en': 'Automated formative & summative marks and grades',
      'hi': 'आकारिक व संकलित स्वचालित अंक प्रविष्टि व ग्रेड',
    },
    'cap_lc_title': {
      'mr': 'शाळा सोडल्याचा दाखला (L.C.) व उतारा',
      'en': 'Leaving Certificate (L.C.) & GR Extract',
      'hi': 'शाला त्याग प्रमाण-पत्र (L.C.) व उद्धरण',
    },
    'cap_lc_desc': {
      'mr': 'रजिस्टर नं. १ चा अधिकृत उतारा व दाखला ट्रॅकिंग',
      'en': 'Official Register No. 1 extract & certificate tracking',
      'hi': 'रजिस्टर क्र. 1 का आधिकारिक उद्धरण व प्रमाण-पत्र ट्रैकिंग',
    },
    'cap_alloc_title': {
      'mr': 'सुरक्षित वर्गशिक्षक वाटप',
      'en': 'Secure Class Teacher Allocation',
      'hi': 'सुरक्षित कक्षाध्यापक आवंटन',
    },
    'cap_alloc_desc': {
      'mr': 'प्रत्येक शिक्षकाला फक्त वाटप वर्गाचा सुरक्षित प्रवेश',
      'en': 'Scoped secure access for each teacher to assigned classes',
      'hi': 'प्रत्येक शिक्षक को केवल आवंटित कक्षाओं तक सुरक्षित पहुंच',
    },
    'cap_offline_title': {
      'mr': '१००% ऑफलाइन सुरक्षित डेटा',
      'en': '100% Offline Secure Data',
      'hi': '100% ऑफलाइन सुरक्षित डेटा',
    },
    'cap_offline_desc': {
      'mr': 'स्थानिक सुरक्षित संचयन, इंटरनेटशिवाय सुरळीत कार्य',
      'en': 'Encrypted local storage, works smoothly without internet',
      'hi': 'स्थानीय सुरक्षित संग्रहण, बिना इंटरनेट सुचारु कार्य',
    },
    'login_version_build': {
      'mr': 'आवृत्ती v{version} • बिल्ड {build}',
      'en': 'Version v{version} • Build {build}',
      'hi': 'संस्करण v{version} • बिल्ड {build}',
    },
    'login_student_title': {
      'mr': 'विद्यार्थी व पालक लॉगिन',
      'en': 'Student & Parent Login',
      'hi': 'छात्र व अभिभावक लॉगिन',
    },
    'login_student_subtitle': {
      'mr': 'विद्यार्थी वैयक्तिक खात्यात थेट प्रवेश करा',
      'en': 'Sign in directly to your personal student account',
      'hi': 'छात्र के व्यक्तिगत खाते में सीधे प्रवेश करें',
    },
    'login_staff_title': {
      'mr': 'प्रणालीमध्ये प्रवेश करा (Sign In)',
      'en': 'Sign In to System',
      'hi': 'प्रणाली में लॉगिन करें (Sign In)',
    },
    'login_staff_subtitle': {
      'mr': 'आपल्या अधिकृत खात्याचे तपशील प्रविष्ट करा',
      'en': 'Enter your authorized staff credentials',
      'hi': 'अपने अधिकृत खाते का विवरण दर्ज करें',
    },
    'tab_student_parent': {
      'mr': 'विद्यार्थी व पालक',
      'en': 'Student & Parent',
      'hi': 'छात्र व अभिभावक',
    },
    'tab_teacher_staff': {
      'mr': 'शिक्षक व कर्मचारी',
      'en': 'Teacher & Staff',
      'hi': 'शिक्षक व कर्मचारी',
    },
    'student_gr_label': {
      'mr': 'जनरल रजिस्टर नंबर (GR No.) / सरल आयडी',
      'en': 'General Register No. (GR No.) / SARAL ID',
      'hi': 'जनरल रजिस्टर नंबर (GR No.) / सरल आईडी',
    },
    'student_gr_hint': {
      'mr': 'आपला GR नंबर किंवा सरल आयडी प्रविष्ट करा',
      'en': 'Enter your GR Number or SARAL ID',
      'hi': 'अपना GR नंबर या सरल आईडी दर्ज करें',
    },
    'student_gr_required': {
      'mr': 'कृपया GR नंबर प्रविष्ट करा',
      'en': 'Please enter GR Number or SARAL ID',
      'hi': 'कृपया GR नंबर दर्ज करें',
    },
    'student_pass_label': {
      'mr': 'पासवर्ड किंवा जन्मतारीख (Password / DOB)',
      'en': 'Password or Date of Birth (Password / DOB)',
      'hi': 'पासवर्ड या जन्मतिथि (Password / DOB)',
    },
    'student_pass_hint': {
      'mr': 'जन्मतारीख (उदा. 15082015) किंवा पासवर्ड',
      'en': 'Date of birth (e.g. 15082015) or password',
      'hi': 'जन्मतिथि (उदा. 15082015) या पासवर्ड',
    },
    'student_pass_required': {
      'mr': 'कृपया पासवर्ड किंवा जन्मतारीख प्रविष्ट करा',
      'en': 'Please enter password or date of birth',
      'hi': 'कृपया पासवर्ड या जन्मतिथि दर्ज करें',
    },
    'student_login_info': {
      'mr': 'प्रत्येक विद्यार्थ्याचे स्वतंत्र वैयक्तिक खाते आहे. पहिल्यांदा लॉगिन करताना जन्मतारीख (उदा. 15082015) किंवा "123" वापरा.',
      'en': 'Each student has an individual account. For first-time login, enter date of birth (e.g. 15082015) or "123".',
      'hi': 'प्रत्येक छात्र का अपना व्यक्तिगत खाता है। पहली बार लॉगिन के लिए जन्मतिथि (उदा. 15082015) या "123" का उपयोग करें।',
    },
    'student_login_submit': {
      'mr': 'विद्यार्थी पोर्टलमध्ये प्रवेश करा',
      'en': 'Enter Student Portal',
      'hi': 'छात्र पोर्टल में प्रवेश करें',
    },
    'staff_username_label': {
      'mr': 'वापरकर्ता नाव (Username / Login ID)',
      'en': 'Username / Login ID',
      'hi': 'उपयोगकर्ता नाम (Username / Login ID)',
    },
    'staff_username_hint': {
      'mr': 'आपले वापरकर्ता नाव प्रविष्ट करा',
      'en': 'Enter your username',
      'hi': 'अपना उपयोगकर्ता नाम दर्ज करें',
    },
    'staff_username_required': {
      'mr': 'कृपया वापरकर्ता नाव प्रविष्ट करा',
      'en': 'Please enter username',
      'hi': 'कृपया उपयोगकर्ता नाम दर्ज करें',
    },
    'staff_pass_label': {
      'mr': 'पासवर्ड (Password)',
      'en': 'Password',
      'hi': 'पासवर्ड (Password)',
    },
    'staff_pass_hint': {
      'mr': 'आपला गुप्त पासवर्ड प्रविष्ट करा',
      'en': 'Enter your password',
      'hi': 'अपना पासवर्ड दर्ज करें',
    },
    'staff_pass_required': {
      'mr': 'कृपया पासवर्ड प्रविष्ट करा',
      'en': 'Please enter password',
      'hi': 'कृपया पासवर्ड दर्ज करें',
    },
    'show_password': {
      'mr': 'पासवर्ड दाखवा',
      'en': 'Show password',
      'hi': 'पासवर्ड दिखाएं',
    },
    'hide_password': {
      'mr': 'पासवर्ड लपवा',
      'en': 'Hide password',
      'hi': 'पासवर्ड छिपाएं',
    },
    'staff_login_submit': {
      'mr': 'लॉगिन करा (Sign In)',
      'en': 'Sign In',
      'hi': 'लॉगिन करें (Sign In)',
    },
    'or_divider': {
      'mr': 'किंवा',
      'en': 'OR',
      'hi': 'या',
    },
    'direct_portal_preview': {
      'mr': 'विद्यार्थी व पालक पोर्टल (थेट पूर्वावलोकन) 📱',
      'en': 'Student & Parent Portal (Direct Preview) 📱',
      'hi': 'छात्र व अभिभावक पोर्टल (सीधा पूर्वावलोकन) 📱',
    },
    'security_footnote': {
      'mr': 'ऑफलाइन सुरक्षित मोड • १००% स्थानिक एन्क्रिप्शन डेटाबेस',
      'en': 'Offline Secure Mode • 100% Local Encrypted Database',
      'hi': 'ऑफलाइन सुरक्षित मोड • 100% स्थानीय एन्क्रिप्टेड डेटाबेस',
    },
    'select_login_role': {
      'mr': 'भूमिका निवडा (Select Login Role):',
      'en': 'Select Login Role:',
      'hi': 'भूमिका चुनें (Select Login Role):',
    },
    'five_roles_badge': {
      'mr': '५ भूमिका',
      'en': '5 Roles',
      'hi': '5 भूमिकाएं',
    },
    'selected_check': {
      'mr': 'निवडले ✓',
      'en': 'Selected ✓',
      'hi': 'चयनित ✓',
    },
    'login_failed_default': {
      'mr': 'लॉगिन अयशस्वी झाले.',
      'en': 'Login failed.',
      'hi': 'लॉगिन विफल रहा।',
    },
    'login_invalid_credentials': {
      'mr': 'अवैध वापरकर्ता नाव किंवा पासवर्ड! कृपया पुन्हा प्रयत्न करा.',
      'en': 'Invalid username or password! Please try again.',
      'hi': 'अमान्य उपयोगकर्ता नाम या पासवर्ड! कृपया पुनः प्रयास करें।',
    },
    'login_role_mismatch': {
      'mr': 'या खात्याची भूमिका "{role}" आहे. कृपया यादीतून तीच भूमिका निवडा.',
      'en': 'This account has role "{role}". Please select the matching role.',
      'hi': 'इस खाते की भूमिका "{role}" है। कृपया सूची से यही भूमिका चुनें।',
    },
    'role_opt_teacher_title': {
      'mr': 'Vargshikshak (वर्गशिक्षक)',
      'en': 'Class Teacher',
      'hi': 'कक्षाध्यापक (Class Teacher)',
    },
    'role_opt_teacher_sub': {
      'mr': 'वाटप केलेल्या वर्गाची उपस्थिती, आकारिक व संकलित नोंदी',
      'en': 'Attendance, formative & summative records for assigned classes',
      'hi': 'आवंटित कक्षा की उपस्थिति, आकारिक व संकलित प्रविष्टियां',
    },
    'role_opt_hm_title': {
      'mr': 'Mukhyadhyapak (मुख्याध्यापक)',
      'en': 'Headmaster',
      'hi': 'प्रधानाध्यापक (Headmaster)',
    },
    'role_opt_hm_sub': {
      'mr': 'शाळा प्रमुख, सर्व वर्ग (इ. १ ते ८), निकाल व दाखले',
      'en': 'School head, all classes (Std 1–8), results & certificates',
      'hi': 'विद्यालय प्रमुख, सभी कक्षाएं (1 से 8), परिणाम व प्रमाण-पत्र',
    },
    'role_opt_peon_title': {
      'mr': 'Shipai (शिपाई)',
      'en': 'Office Staff (Peon)',
      'hi': 'कार्यालयीन कर्मचारी (शिपाई)',
    },
    'role_opt_peon_sub': {
      'mr': 'शालेय कार्यालयीन कामकाज, विद्यार्थी यादी व दाखले सहाय्य',
      'en': 'School office tasks, student list & certificate assistance',
      'hi': 'विद्यालयीन कार्यालय कार्य, छात्र सूची व प्रमाण-पत्र सहायता',
    },
    'role_opt_admin_title': {
      'mr': 'Admin (प्रशासक)',
      'en': 'Administrator (Admin)',
      'hi': 'प्रशासक (Admin)',
    },
    'role_opt_admin_sub': {
      'mr': 'शाळा प्रणाली व्यवस्थापक, शिक्षक वाटप व नियंत्रण',
      'en': 'School system administrator, teacher allocation & control',
      'hi': 'शाला प्रणाली व्यवस्थापक, शिक्षक आवंटन व नियंत्रण',
    },
    'role_opt_superadmin_title': {
      'mr': 'Superadmin (सुपर ॲडमीन)',
      'en': 'Superadmin',
      'hi': 'सुपर एडमिन (Superadmin)',
    },
    'role_opt_superadmin_sub': {
      'mr': 'सर्वोच्च अधिकार, संपूर्ण प्रणाली सेटिंग्ज व बॅकअप',
      'en': 'Full privileges, complete system settings & backup',
      'hi': 'सर्वोच्च अधिकार, संपूर्ण प्रणाली सेटिंग्स व बैकअप',
    },

    // Sidebar & Navigation Shell
    'superadmin_full_badge': {
      'mr': 'सुपर ॲडमिन (सर्वोच्च अधिकार)',
      'en': 'Super Admin (Full Control)',
      'hi': 'सुपर एडमिन (सर्वोच्च अधिकार)',
    },
    'admin_full_badge': {
      'mr': '{role} (पूर्ण अधिकार)',
      'en': '{role} (Full Access)',
      'hi': '{role} (पूर्ण अधिकार)',
    },
    'section_student_zone': {
      'mr': 'विद्यार्थी व पालक कॉर्नर (Student Zone)',
      'en': 'Student & Parent Zone',
      'hi': 'छात्र व अभिभावक कॉर्नर (Student Zone)',
    },
    'section_cce_pro': {
      'mr': 'शैक्षणिक व निकाल कामकाज (CCE Pro)',
      'en': 'Academics & Results (CCE Pro)',
      'hi': 'शैक्षणिक व परीक्षा कार्य (CCE Pro)',
    },
    'section_zp_registers': {
      'mr': '🏛️ जि.प. शाळा वैधानिक नोंदवह्या (ZP Statutory Registers)',
      'en': '🏛️ ZP School Statutory Registers',
      'hi': '🏛️ जिला परिषद शाला वैधानिक पंजियां',
    },
    'new_update_badge': {
      'mr': 'नवीन अपडेट: v{version}',
      'en': 'New Update: v{version}',
      'hi': 'नया अपडेट: v{version}',
    },
    'supabase_connected': {
      'mr': 'Supabase कनेक्टेड',
      'en': 'Supabase Connected',
      'hi': 'Supabase कनेक्टेड',
    },
    'offline_mode_safe': {
      'mr': 'ऑफलाइन मोड (सुरक्षित)',
      'en': 'Offline Mode (Secure)',
      'hi': 'ऑफलाइन मोड (सुरक्षित)',
    },
    'checking_update': {
      'mr': 'तपासत आहे...',
      'en': 'Checking...',
      'hi': 'जांच हो रही है...',
    },
    'check_update_btn': {
      'mr': 'अपडेट तपासा 🔄',
      'en': 'Check Updates 🔄',
      'hi': 'अपडेट जांचें 🔄',
    },
    'software_up_to_date': {
      'mr': 'आपले सॉफ्टवेअर अद्ययावत आहे!',
      'en': 'Your software is up to date!',
      'hi': 'आपका सॉफ्टवेयर अद्यतन है!',
    },
    'sidebar_logout_title': {
      'mr': 'लॉगआउट करा',
      'en': 'Sign Out',
      'hi': 'लॉगआउट करें',
    },
    'sidebar_logout_confirm': {
      'mr': 'तुम्हाला खाते ({name}) मधून लॉगआउट करायचे आहे का?',
      'en': 'Are you sure you want to sign out of {name}?',
      'hi': 'क्या आप खाते ({name}) से लॉगआउट करना चाहते हैं?',
    },
    'cancel_short': {
      'mr': 'रद्द करा',
      'en': 'Cancel',
      'hi': 'रद्द करें',
    },
    'logout_short': {
      'mr': 'लॉगआउट',
      'en': 'Sign Out',
      'hi': 'लॉगआउट',
    },
    'open_menu_tooltip': {
      'mr': 'मेनू उघडा',
      'en': 'Open Menu',
      'hi': 'मेनू खोलें',
    },
    'nav_back': {
      'mr': 'मागे जा',
      'en': 'Back',
      'hi': 'पीछे जाएं',
    },
    'nav_forward': {
      'mr': 'पुढे जा',
      'en': 'Forward',
      'hi': 'आगे जाएं',
    },
    'nav_home_dashboard': {
      'mr': 'डॅशबोर्ड',
      'en': 'Dashboard',
      'hi': 'डैशबोर्ड',
    },
    'nav_home_portal': {
      'mr': 'पोर्टल',
      'en': 'Portal',
      'hi': 'पोर्टल',
    },
    'nav_back_tooltip': {
      'mr': 'मागे जा (Alt + ←)',
      'en': 'Back (Alt + ←)',
      'hi': 'पीछे जाएं (Alt + ←)',
    },
    'nav_back_to_tooltip': {
      'mr': 'मागे जा: {title} (Alt + ←)',
      'en': 'Back to: {title} (Alt + ←)',
      'hi': 'पीछे जाएं: {title} (Alt + ←)',
    },
    'nav_at_home_tooltip': {
      'mr': 'आपण मुख्य पानावर आहात',
      'en': 'You are on the home page',
      'hi': 'आप मुख्य पृष्ठ पर हैं',
    },
    'nav_forward_tooltip': {
      'mr': 'पुढे जा (Alt + →)',
      'en': 'Forward (Alt + →)',
      'hi': 'आगे जाएं (Alt + →)',
    },
    'nav_forward_to_tooltip': {
      'mr': 'पुढे जा: {title} (Alt + →)',
      'en': 'Forward to: {title} (Alt + →)',
      'hi': 'आगे जाएं: {title} (Alt + →)',
    },
    'nav_no_forward_tooltip': {
      'mr': 'पुढील पान उपलब्ध नाही',
      'en': 'No forward page available',
      'hi': 'अगला पृष्ठ उपलब्ध नहीं है',
    },

    // Sidebar / WindowsPageNavBar Screen Labels (preserve exact Marathi test strings)
    'menu_stu_15': {
      'mr': 'अभ्यासक्रम, गृहपाठ व परीक्षा (Portal 📱)',
      'en': 'Syllabus, Homework & Exams (Portal 📱)',
      'hi': 'पाठ्यक्रम, गृहकार्य व परीक्षा (Portal 📱)',
    },
    'menu_stu_5': {
      'mr': 'माझी उपस्थिती (Attendance)',
      'en': 'My Attendance',
      'hi': 'मेरी उपस्थिति (Attendance)',
    },
    'menu_stu_6': {
      'mr': 'प्रगती पुस्तक (Report Card)',
      'en': 'Progress Card (Report Card)',
      'hi': 'प्रगति पत्र (Report Card)',
    },
    'menu_stu_25': {
      'mr': 'डिजिटल ओळखपत्र (ID Card 🪪)',
      'en': 'Digital ID Card 🪪',
      'hi': 'डिजिटल पहचान पत्र (ID Card 🪪)',
    },
    'menu_stu_27': {
      'mr': 'ई-बुक्स व अभ्यासक्रम (E-Books 📚)',
      'en': 'E-Books & Syllabus 📚',
      'hi': 'ई-पुस्तकें व पाठ्यक्रम (E-Books 📚)',
    },
    'menu_0': {
      'mr': 'डॅशबोर्ड (Dashboard)',
      'en': 'Dashboard',
      'hi': 'डैशबोर्ड (Dashboard)',
    },
    'menu_1': {
      'mr': 'सॉफ्टवेअर सेटिंग्ज (School Settings)',
      'en': 'School Settings',
      'hi': 'सॉफ्टवेयर सेटिंग्स (School Settings)',
    },
    'menu_2': {
      'mr': 'विद्यार्थी यादी (Students)',
      'en': 'Students List',
      'hi': 'छात्र सूची (Students)',
    },
    'menu_3': {
      'mr': 'आकारिक-संकलित गुणनोंद (Marks)',
      'en': 'Marks Entry (FA & SA)',
      'hi': 'आकारिक-संकलित अंक (Marks)',
    },
    'menu_4': {
      'mr': 'वर्णनात्मक नोंदी (Remarks)',
      'en': 'Descriptive Remarks',
      'hi': 'वर्णनात्मक टिप्पणियां (Remarks)',
    },
    'menu_5': {
      'mr': 'माहेवार उपस्थिती (Attendance)',
      'en': 'Monthly Attendance',
      'hi': 'मासिक उपस्थिति (Attendance)',
    },
    'menu_6': {
      'mr': 'प्रगती पुस्तक (Progress Card)',
      'en': 'Progress Card',
      'hi': 'प्रगति पत्र (Progress Card)',
    },
    'menu_7': {
      'mr': 'निकाल पत्रक (Result Gazette)',
      'en': 'Result Gazette',
      'hi': 'परीक्षा परिणाम (Result Gazette)',
    },
    'menu_8': {
      'mr': 'ओळखपत्रे / बोनाफाईड (Certificates)',
      'en': 'ID Cards / Bonafide Certificates',
      'hi': 'पहचान पत्र / बोनाफाइड प्रमाण-पत्र',
    },
    'menu_9': {
      'mr': 'शाळा सोडल्याचा दाखला (L.C.)',
      'en': 'Leaving Certificate (L.C.)',
      'hi': 'शाला त्याग प्रमाण-पत्र (L.C.)',
    },
    'menu_10': {
      'mr': 'रजिस्टर नं. १ उतारा (GR Extract)',
      'en': 'Register No. 1 (GR Extract)',
      'hi': 'रजिस्टर क्र. 1 उद्धरण (GR Extract)',
    },
    'menu_11': {
      'mr': 'वर्ष व वर्गनिहाय नोंद (Yearly Archive)',
      'en': 'Yearly Class Archive',
      'hi': 'वर्ष व कक्षावार सूची (Yearly Archive)',
    },
    'menu_12': {
      'mr': 'सांख्यिकी तक्ता (Statistics)',
      'en': 'Statistics',
      'hi': 'सांख्यिकी तालिका (Statistics)',
    },
    'menu_13': {
      'mr': 'वर्गोन्नती (Promotion)',
      'en': 'Student Promotion',
      'hi': 'कक्षा पदोन्नति (Promotion)',
    },
    'menu_14': {
      'mr': 'शिक्षक वाटप (Teacher Allocation)',
      'en': 'Teacher Allocation',
      'hi': 'शिक्षक आवंटन (Teacher Allocation)',
    },
    'menu_15': {
      'mr': 'विद्यार्थी-पालक ॲप (Portal 📱)',
      'en': 'Student & Parent Portal 📱',
      'hi': 'छात्र-अभिभावक ऐप (Portal 📱)',
    },
    'menu_16': {
      'mr': 'स्वाध्याय व परीक्षा (HW & Exams)',
      'en': 'Homework & Exams',
      'hi': 'गृहकार्य व परीक्षा (HW & Exams)',
    },
    'menu_17': {
      'mr': 'शालेय पोषण आहार (PM POSHAN 🍲)',
      'en': 'Mid-Day Meal (PM POSHAN 🍲)',
      'hi': 'मध्याह्न भोजन (PM POSHAN 🍲)',
    },
    'menu_18': {
      'mr': 'मोफत पाठ्यपुस्तके व गणवेश (समग्र शिक्षा 📚)',
      'en': 'Free Textbooks & Uniforms 📚',
      'hi': 'मुफ्त पाठ्यपुस्तकें व गणवेश 📚',
    },
    'menu_19': {
      'mr': 'मासिक उपस्थिती गोषवारा (Form A/B 📊)',
      'en': 'Monthly Attendance Abstract (Form A/B 📊)',
      'hi': 'मासिक उपस्थिति सार (Form A/B 📊)',
    },
    'menu_20': {
      'mr': 'शाळा व्यवस्थापन समिती (SMC ठराव वही 👥)',
      'en': 'SMC & Resolutions Register 👥',
      'hi': 'विद्यालय प्रबंधन समिति (SMC 👥)',
    },
    'menu_21': {
      'mr': 'शालेय मृतसाठा नोंदवही (Dead Stock 🪑)',
      'en': 'Dead Stock Register 🪑',
      'hi': 'मृत भंडार पंजी (Dead Stock 🪑)',
    },
    'menu_22': {
      'mr': 'ग्रंथालय नोंदवही (Library Register 📖)',
      'en': 'Library Register 📖',
      'hi': 'पुस्तकालय पंजी (Library Register 📖)',
    },
    'menu_23': {
      'mr': 'शिक्षक रजा व हालचाल वही (Service 📝)',
      'en': 'Teacher Leave & Service Register 📝',
      'hi': 'शिक्षक अवकाश व सेवा पंजी 📝',
    },
    'menu_24': {
      'mr': 'आवक-जावक व आरोग्य (RBSK 🏥)',
      'en': 'Inward-Outward & Health (RBSK 🏥)',
      'hi': 'आवक-जावक व स्वास्थ्य (RBSK 🏥)',
    },
    'menu_25': {
      'mr': 'डिजिटल ओळखपत्रे (ID Cards 🪪)',
      'en': 'Digital ID Cards 🪪',
      'hi': 'डिजिटल पहचान पत्र (ID Cards 🪪)',
    },
    'menu_26': {
      'mr': 'सरळ व U-DISE+ सिंक (SARAL Sync 🔄)',
      'en': 'SARAL & U-DISE+ Sync 🔄',
      'hi': 'सरल व U-DISE+ सिंक 🔄',
    },
    'menu_27': {
      'mr': 'ई-पुस्तके व अभ्यासक्रम (E-Books 📚)',
      'en': 'E-Books & Curriculum 📚',
      'hi': 'ई-पुस्तकें व पाठ्यक्रम 📚',
    },

    // Dashboard Screen
    'dash_class_title': {
      'mr': 'इ. {std} ({div})',
      'en': 'Class {std} ({div})',
      'hi': 'कक्षा {std} ({div})',
    },
    'dash_class_subtitle': {
      'mr': 'सत्र {sem} चालू वर्ग',
      'en': 'Sem {sem} Current Class',
      'hi': 'सत्र {sem} वर्तमान कक्षा',
    },
    'dash_ebooks_btn': {
      'mr': 'ई-पुस्तके 📚',
      'en': 'E-Books 📚',
      'hi': 'ई-पुस्तकें 📚',
    },
    'dash_update_available': {
      'mr': 'नवीन अपडेट उपलब्ध: v{latest}',
      'en': 'New Update Available: v{latest}',
      'hi': 'नया अपडेट उपलब्ध: v{latest}',
    },
    'dash_update_desc': {
      'mr': 'सध्याची आवृत्ती: v{current} • थेट अपडेट करण्यासाठी क्लिक करा',
      'en': 'Current version: v{current} • Click to update directly',
      'hi': 'वर्तमान संस्करण: v{current} • सीधे अपडेट करने के लिए क्लिक करें',
    },
    'update_btn_short': {
      'mr': 'अपडेट करा',
      'en': 'Update',
      'hi': 'अपडेट करें',
    },
    'dash_header_meta': {
      'mr': '{sanstha} • U-DISE: {udise} • केंद्र: {cluster} • ता. {taluka} जि. {district}',
      'en': '{sanstha} • U-DISE: {udise} • Cluster: {cluster} • Block: {taluka}, Dist: {district}',
      'hi': '{sanstha} • U-DISE: {udise} • केंद्र: {cluster} • ब्लॉक: {taluka}, जिला: {district}',
    },
    'qa_settings_title': {
      'mr': 'सॉफ्टवेअर सेटिंग्ज',
      'en': 'Software Settings',
      'hi': 'सॉफ्टवेयर सेटिंग्स',
    },
    'qa_settings_desc': {
      'mr': 'शाळा माहिती, लोगो, स्वाक्षरी, Supabase',
      'en': 'School info, logo, signature, Supabase',
      'hi': 'शाला जानकारी, लोगो, हस्ताक्षर, Supabase',
    },
    'qa_marks_title': {
      'mr': 'आकारिक-संकलित गुणनोंद',
      'en': 'Formative & Summative Marks',
      'hi': 'आकारिक-संकलित अंक प्रविष्टि',
    },
    'qa_marks_desc': {
      'mr': 'सत्रनिहाय विषयनिहाय गुणनोंद तक्ता',
      'en': 'Term & subject-wise marks entry sheet',
      'hi': 'सत्रवार व विषयवार अंक प्रविष्टि तालिका',
    },
    'qa_remarks_title': {
      'mr': 'वर्णनात्मक नोंदी (Remarks)',
      'en': 'Descriptive Remarks',
      'hi': 'वर्णनात्मक टिप्पणियां (Remarks)',
    },
    'qa_remarks_desc': {
      'mr': 'पूर्वनिर्धारित व सानुकूल वर्णनात्मक नोंदी',
      'en': 'Preset & custom descriptive notes',
      'hi': 'पूर्वनिर्धारित व कस्टम वर्णनात्मक टिप्पणियां',
    },
    'qa_attendance_title': {
      'mr': 'माहेवार उपस्थिती (Attendance)',
      'en': 'Monthly Attendance',
      'hi': 'मासिक उपस्थिति (Attendance)',
    },
    'qa_attendance_desc': {
      'mr': 'जून ते एप्रिल हजेरी व टक्केवारी',
      'en': 'June to April attendance & percentage',
      'hi': 'जून से अप्रैल उपस्थिति व प्रतिशत',
    },
    'qa_report_card_title': {
      'mr': 'प्रगती पुस्तक (Report Card)',
      'en': 'Progress Card (Report Card)',
      'hi': 'प्रगति पत्र (Report Card)',
    },
    'qa_report_card_desc': {
      'mr': 'रंगीबेरंगी व क्लासिक प्रगती पत्रके',
      'en': 'Colorful & classic student report cards',
      'hi': 'रंगीन व क्लासिक प्रगति पत्रक',
    },
    'qa_gazette_title': {
      'mr': 'निकाल पत्रक (Result Gazette)',
      'en': 'Result Gazette',
      'hi': 'परीक्षा परिणाम (Result Gazette)',
    },
    'qa_gazette_desc': {
      'mr': 'वार्षिक एकत्रित निकालपत्रक व एक्सेल',
      'en': 'Annual consolidated result sheet & Excel',
      'hi': 'वार्षिक समेकित परिणाम पत्रक व एक्सेल',
    },
    'qa_bonafide_title': {
      'mr': 'बोनाफाईड व ओळखपत्रे',
      'en': 'Bonafide & Certificates',
      'hi': 'बोनाफाइड व प्रमाण-पत्र',
    },
    'qa_bonafide_desc': {
      'mr': 'दाखला प्रमाणपत्र व विद्यार्थी आयकार्ड',
      'en': 'Bonafide certificates & student ID cards',
      'hi': 'बोनाफाइड प्रमाण-पत्र व छात्र आईडी कार्ड',
    },
    'qa_lc_title': {
      'mr': 'शाळा सोडल्याचा दाखला (L.C.)',
      'en': 'School Leaving Certificate (L.C.)',
      'hi': 'शाला त्याग प्रमाण-पत्र (L.C.)',
    },
    'qa_lc_desc': {
      'mr': 'अस्सल/द्वितीय प्रत, लाल बॉर्डर व प्रिंट',
      'en': 'Original/Duplicate copy, red border & print',
      'hi': 'मूल/द्वितीय प्रति, लाल बॉर्डर व प्रिंट',
    },
    'qa_gr_title': {
      'mr': 'रजिस्टर नं. १ चा उतारा',
      'en': 'Register No. 1 Extract',
      'hi': 'रजिस्टर क्र. 1 का उद्धरण',
    },
    'qa_gr_desc': {
      'mr': 'चालू व माजी विद्यार्थ्यांचा GR उतारा',
      'en': 'GR extract for current & past students',
      'hi': 'वर्तमान व पूर्व छात्रों का GR उद्धरण',
    },
    'qa_yearly_title': {
      'mr': 'वर्ष व वर्गनिहाय नोंद',
      'en': 'Yearly & Class-wise Records',
      'hi': 'वर्ष व कक्षावार पंजी',
    },
    'qa_yearly_desc': {
      'mr': 'सर्व शैक्षणिक वर्षांची वर्गनिहाय यादी',
      'en': 'Class-wise lists across all academic years',
      'hi': 'सभी शैक्षणिक सत्रों की कक्षावार सूची',
    },
    'qa_stats_title': {
      'mr': 'सांख्यिकी तक्ता (Statistics)',
      'en': 'Statistics Chart',
      'hi': 'सांख्यिकी तालिका (Statistics)',
    },
    'qa_stats_desc': {
      'mr': 'जातीनिहाय व वयोगटनिहाय सांख्यिकी',
      'en': 'Category-wise & age-wise analytics',
      'hi': 'जातिवार व आयुवार सांख्यिकी',
    },
    'qa_promo_title': {
      'mr': 'वर्गोन्नती (Promotion)',
      'en': 'Student Promotion',
      'hi': 'कक्षा पदोन्नति (Promotion)',
    },
    'qa_promo_desc': {
      'mr': 'पुढील वर्गात एका क्लिकवर स्थलांतर',
      'en': 'Promote students to next class in one click',
      'hi': 'एक क्लिक में अगली कक्षा में पदोन्नत करें',
    },
    'qa_alloc_title': {
      'mr': 'शिक्षक वाटप (Allocation)',
      'en': 'Teacher Allocation',
      'hi': 'शिक्षक आवंटन (Allocation)',
    },
    'qa_alloc_desc': {
      'mr': 'शिक्षकांना एकापेक्षा जास्त वर्ग वाटप',
      'en': 'Assign multiple classes to teachers',
      'hi': 'शिक्षकों को एक से अधिक कक्षाएं आवंटित करें',
    },
    'qa_hw_title': {
      'mr': 'स्वाध्याय व ऑनलाइन परीक्षा',
      'en': 'Homework & Online Exams',
      'hi': 'गृहकार्य व ऑनलाइन परीक्षा',
    },
    'qa_hw_desc': {
      'mr': 'विद्यार्थ्यांना गृहपाठ व ऑनलाइन परीक्षा देणे',
      'en': 'Assign homework and tests to students',
      'hi': 'छात्रों को गृहकार्य व ऑनलाइन परीक्षा दें',
    },
    'qa_ebooks_title': {
      'mr': 'ई-पुस्तके व अभ्यासक्रम 📚',
      'en': 'E-Books & Curriculum 📚',
      'hi': 'ई-पुस्तकें व पाठ्यक्रम 📚',
    },
    'qa_ebooks_desc': {
      'mr': 'इ. १ ते ७ सर्व विषयांची बालभारती पुस्तके',
      'en': 'Std 1–7 Balbharati textbooks & syllabus',
      'hi': 'कक्षा 1 से 7 सभी विषयों की बालभारती पुस्तकें',
    },
    'qa_portal_title': {
      'mr': 'विद्यार्थी-पालक पोर्टल 📱',
      'en': 'Student-Parent Portal 📱',
      'hi': 'छात्र-अभिभावक पोर्टल 📱',
    },
    'qa_portal_desc': {
      'mr': 'Android ॲप प्रिव्ह्यू व विद्यार्थी डॅशबोर्ड',
      'en': 'Android app preview & student dashboard',
      'hi': 'Android ऐप प्रीव्यू व छात्र डैशबोर्ड',
    },
    'zp_mdm_title': {
      'mr': 'शालेय पोषण आहार (MDM)',
      'en': 'Mid-Day Meal (MDM)',
      'hi': 'मध्याह्न भोजन (MDM)',
    },
    'zp_mdm_desc': {
      'mr': 'दैनिक हजेरी, धान्य साठा व मासिक बिल',
      'en': 'Daily attendance, grain stock & monthly bill',
      'hi': 'दैनिक उपस्थिति, अनाज स्टॉक व मासिक बिल',
    },
    'zp_ent_title': {
      'mr': 'मोफत पाठ्यपुस्तके व गणवेश',
      'en': 'Free Textbooks & Uniforms',
      'hi': 'मुफ्त पाठ्यपुस्तकें व गणवेश',
    },
    'zp_ent_desc': {
      'mr': 'समग्र शिक्षा वाटप व पावती रजिस्टर',
      'en': 'Samagra Shiksha distribution & receipt register',
      'hi': 'समग्र शिक्षा वितरण व पावती पंजी',
    },
    'zp_att_abs_title': {
      'mr': 'मासिक उपस्थिती गोषवारा',
      'en': 'Monthly Attendance Abstract',
      'hi': 'मासिक उपस्थिति सार',
    },
    'zp_att_abs_desc': {
      'mr': 'Form A/B जातनिहाय मुले-मुली हजेरी',
      'en': 'Form A/B category-wise boys/girls summary',
      'hi': 'Form A/B जातिवार छात्र-छात्रा उपस्थिति',
    },
    'zp_smc_title': {
      'mr': 'शाळा व्यवस्थापन समिती (SMC)',
      'en': 'School Management Committee (SMC)',
      'hi': 'विद्यालय प्रबंधन समिति (SMC)',
    },
    'zp_smc_desc': {
      'mr': 'कार्यकारिणी व मासिक सभा ठराव वही',
      'en': 'Committee members & monthly resolutions',
      'hi': 'कार्यकारिणी व मासिक सभा प्रस्ताव पंजी',
    },
    'zp_deadstock_title': {
      'mr': 'मृतसाठा नोंदवही (Dead Stock)',
      'en': 'Dead Stock Register',
      'hi': 'मृत भंडार पंजी (Dead Stock)',
    },
    'zp_deadstock_desc': {
      'mr': 'नमुना १ ते ५ फर्निचर, डिजिटल साहित्य',
      'en': 'Form 1–5 furniture & digital equipment',
      'hi': 'प्रपत्र 1 से 5 फर्नीचर व डिजिटल सामग्री',
    },
    'zp_library_title': {
      'mr': 'ग्रंथालय नोंदवही (Library)',
      'en': 'Library Register',
      'hi': 'पुस्तकालय पंजी (Library)',
    },
    'zp_library_desc': {
      'mr': 'ॲक्सेशन वही व पुस्तक देवाणघेवाण',
      'en': 'Accession register & book issue/return',
      'hi': 'प्रवेश पंजी व पुस्तक आदान-प्रदान',
    },
    'zp_service_title': {
      'mr': 'शिक्षक रजा व हालचाल वही',
      'en': 'Teacher Leave & Movement',
      'hi': 'शिक्षक अवकाश व संचलन पंजी',
    },
    'zp_service_desc': {
      'mr': 'किरकोळ रजा खातावणी व Movement',
      'en': 'Casual leave ledger & movement register',
      'hi': 'आकस्मिक अवकाश खाता व संचलन पंजी',
    },
    'zp_rbsk_title': {
      'mr': 'आवक-जावक व आरोग्य (RBSK)',
      'en': 'Inward-Outward & Health (RBSK)',
      'hi': 'आवक-जावक व स्वास्थ्य (RBSK)',
    },
    'zp_rbsk_desc': {
      'mr': 'शासकीय पत्रव्यवहार व आरोग्य तपासणी',
      'en': 'Official correspondence & health checkups',
      'hi': 'शासकीय पत्राचार व स्वास्थ्य जांच',
    },
    'zp_idcard_title': {
      'mr': 'डिजिटल ओळखपत्रे (ID Cards)',
      'en': 'Digital ID Cards',
      'hi': 'डिजिटल पहचान पत्र (ID Cards)',
    },
    'zp_idcard_desc': {
      'mr': 'प्रिंट-रेडी विद्यार्थी रंगीत आयकार्ड्स',
      'en': 'Print-ready colorful student ID cards',
      'hi': 'प्रिंट-रेडी रंगीन छात्र पहचान पत्र',
    },
    'zp_saral_title': {
      'mr': 'सरळ (SARAL) व U-DISE+ सिंक',
      'en': 'SARAL & U-DISE+ Sync',
      'hi': 'सरल व U-DISE+ सिंक',
    },
    'zp_saral_desc': {
      'mr': 'एक्सेल बल्क इंपोर्ट/एक्सपोर्ट व DCF',
      'en': 'Excel bulk import/export & DCF reports',
      'hi': 'एक्सेल बल्क इम्पोर्ट/एक्सपोर्ट व DCF',
    },

    // Student & Parent Portal Screen
    'portal_appbar_title': {
      'mr': 'विद्यार्थी व पालक पोर्टल 📱',
      'en': 'Student & Parent Portal 📱',
      'hi': 'छात्र व अभिभावक पोर्टल 📱',
    },
    'personal_account': {
      'mr': 'वैयक्तिक खाते',
      'en': 'Personal Account',
      'hi': 'व्यक्तिगत खाता',
    },
    'portal_logout_confirm': {
      'mr': 'तुम्हाला विद्यार्थी खात्यातून बाहेर पडायचे आहे का?',
      'en': 'Are you sure you want to sign out of the student account?',
      'hi': 'क्या आप छात्र खाते से बाहर निकलना चाहते हैं?',
    },
    'portal_no_student_info': {
      'mr': 'विद्यार्थी माहिती उपलब्ध नाही.',
      'en': 'No student information available.',
      'hi': 'छात्र की जानकारी उपलब्ध नहीं है।',
    },
    'portal_lc_closed': {
      'mr': 'प्रवेश बंद (Access Closed)',
      'en': 'Access Closed',
      'hi': 'प्रवेश बंद (Access Closed)',
    },
    'portal_lc_issued_title': {
      'mr': 'शाळा सोडल्याचा दाखला (L.C.) वितरित केला आहे',
      'en': 'School Leaving Certificate (L.C.) Issued',
      'hi': 'शाला त्याग प्रमाण-पत्र (L.C.) जारी किया गया है',
    },
    'portal_lc_issued_body': {
      'mr': 'विद्यार्थी: {name} (GR: {gr})\nया विद्यार्थ्याला शाळा सोडल्याचा दाखला{lc} दिल्यामुळे विद्यार्थी पोर्टलचा ॲक्सेस बंद करण्यात आला आहे.\n\nविंडोज सॉफ्टवेअरमध्ये जनरल रजिस्टर नं. १ व दाखल्याचे सर्व शासकीय रेकॉर्ड कायमस्वरूपी सुरक्षित आहेत.',
      'en': 'Student: {name} (GR: {gr})\nAccess to the student portal is closed because a School Leaving Certificate{lc} has been issued.\n\nAll General Register No. 1 and certificate records remain safely preserved in the school Windows software.',
      'hi': 'छात्र: {name} (GR: {gr})\nइस छात्र को शाला त्याग प्रमाण-पत्र{lc} जारी किए जाने के कारण छात्र पोर्टल का एक्सेस बंद कर दिया गया है।\n\nविंडोज सॉफ्टवेयर में जनरल रजिस्टर क्र. 1 व प्रमाण-पत्र के सभी रिकॉर्ड सुरक्षित हैं।',
    },
    'portal_std_badge': {
      'mr': 'इ. {std} वी ({div})',
      'en': 'Std {std} ({div})',
      'hi': 'कक्षा {std} ({div})',
    },
    'portal_roll_label': {
      'mr': 'हजेरी क्र: {roll}',
      'en': 'Roll No: {roll}',
      'hi': 'अनुक्रमांक: {roll}',
    },
    'portal_greeting': {
      'mr': 'नमस्ते, {name}! 🌟',
      'en': 'Hello, {name}! 🌟',
      'hi': 'नमस्ते, {name}! 🌟',
    },
    'portal_greeting_sub': {
      'mr': 'आपल्या अभ्यास प्रगतीची सद्यस्थिती येथे उपलब्ध आहे. नियमित अभ्यास करा आणि यश मिळवा!',
      'en': 'Your study progress is available here. Study regularly and succeed!',
      'hi': 'आपकी अध्ययन प्रगति की वर्तमान स्थिति यहां उपलब्ध है। नियमित अभ्यास करें और सफलता पाएं!',
    },
    'portal_att_pct': {
      'mr': 'उपस्थिती प्रमाण',
      'en': 'Attendance Rate',
      'hi': 'उपस्थिति प्रतिशत',
    },
    'portal_days_ratio': {
      'mr': '{present} / {total} दिवस',
      'en': '{present} / {total} days',
      'hi': '{present} / {total} दिन',
    },
    'portal_pending_hw': {
      'mr': 'प्रलंबित अभ्यास',
      'en': 'Pending Homework',
      'hi': 'लंबित गृहकार्य',
    },
    'portal_hw_count': {
      'mr': '{count} स्वाध्याय',
      'en': '{count} Tasks',
      'hi': '{count} कार्य',
    },
    'portal_all_done': {
      'mr': 'सर्व पूर्ण! 🎉',
      'en': 'All Done! 🎉',
      'hi': 'सभी पूर्ण! 🎉',
    },
    'portal_complete_soon': {
      'mr': 'तात्काळ पूर्ण करा',
      'en': 'Complete soon',
      'hi': 'शीघ्र पूरा करें',
    },
    'portal_exams_taken': {
      'mr': 'दिलेल्या परीक्षा',
      'en': 'Exams Taken',
      'hi': 'दी गई परीक्षाएं',
    },
    'portal_last_grade': {
      'mr': 'शेवटची श्रेणी: {grade}',
      'en': 'Last Grade: {grade}',
      'hi': 'अंतिम ग्रेड: {grade}',
    },
    'portal_test_pending': {
      'mr': 'चाचणी बाकी आहे',
      'en': 'Test pending',
      'hi': 'परीक्षा बाकी है',
    },
    'portal_elearning_subjects': {
      'mr': 'ई-लर्निंग विषय',
      'en': 'E-Learning Subjects',
      'hi': 'ई-लर्निंग विषय',
    },
    'portal_subjects_count': {
      'mr': '{count} विषय',
      'en': '{count} Subjects',
      'hi': '{count} विषय',
    },
    'portal_balbharati_curriculum': {
      'mr': 'पुणे बालभारती अभ्यासक्रम',
      'en': 'Pune Balbharati Syllabus',
      'hi': 'पुणे बालभारती पाठ्यक्रम',
    },
    'portal_todays_hw': {
      'mr': 'आजचा घरचा अभ्यास (स्वाध्याय)',
      'en': 'Today\'s Homework',
      'hi': 'आज का गृहकार्य',
    },
    'portal_view_all': {
      'mr': 'सर्व पाहा >',
      'en': 'View All >',
      'hi': 'सभी देखें >',
    },
    'portal_no_hw': {
      'mr': 'आज कोणताही गृहपाठ दिलेला नाही.',
      'en': 'No homework assigned today.',
      'hi': 'आज कोई गृहकार्य नहीं दिया गया है।',
    },
    'portal_practice_exams': {
      'mr': 'सराव ऑनलाइन परीक्षा',
      'en': 'Practice Online Exams',
      'hi': 'ऑनलाइन अभ्यास परीक्षाएं',
    },
    'portal_all_exams': {
      'mr': 'सर्व परीक्षा >',
      'en': 'All Exams >',
      'hi': 'सभी परीक्षाएं >',
    },
    'portal_no_exams': {
      'mr': 'सध्या कोणतीही नवीन परीक्षा उपलब्ध नाही.',
      'en': 'No new exams available right now.',
      'hi': 'वर्तमान में कोई नई परीक्षा उपलब्ध नहीं है।',
    },
    'portal_yearly_att': {
      'mr': 'वार्षिक उपस्थिती प्रमाण',
      'en': 'Annual Attendance Rate',
      'hi': 'वार्षिक उपस्थिति प्रतिशत',
    },
    'portal_excellent_att': {
      'mr': 'उत्कृष्ट उपस्थिती! (नियमित विद्यार्थी)',
      'en': 'Excellent Attendance! (Regular Student)',
      'hi': 'उत्कृष्ट उपस्थिति! (नियमित छात्र)',
    },
    'portal_low_att': {
      'mr': 'उपस्थिती कमी आहे, कृपया लक्ष द्या.',
      'en': 'Attendance is low, please pay attention.',
      'hi': 'उपस्थिति कम है, कृपया ध्यान दें।',
    },
    'portal_working_days': {
      'mr': 'एकूण कामाचे दिवस',
      'en': 'Total Working Days',
      'hi': 'कुल कार्य दिवस',
    },
    'portal_present_days': {
      'mr': 'उपस्थित दिवस',
      'en': 'Present Days',
      'hi': 'उपस्थित दिवस',
    },
    'portal_absent_days': {
      'mr': 'गैरहजर दिवस',
      'en': 'Absent Days',
      'hi': 'अनुपस्थित दिवस',
    },
    'portal_days_unit': {
      'mr': '{days} दिवस',
      'en': '{days} days',
      'hi': '{days} दिन',
    },
    'portal_monthly_att_title': {
      'mr': 'महिनानिहाय उपस्थिती तपशील (जून ते एप्रिल)',
      'en': 'Monthly Attendance Details (June to April)',
      'hi': 'मासिक उपस्थिति विवरण (जून से अप्रैल)',
    },
    'portal_filter_label': {
      'mr': 'गाळणी (Filter):',
      'en': 'Filter:',
      'hi': 'फ़िल्टर (Filter):',
    },
    'portal_filter_all': {
      'mr': 'सर्व ({count})',
      'en': 'All ({count})',
      'hi': 'सभी ({count})',
    },
    'portal_filter_pending': {
      'mr': 'बाकी ({count})',
      'en': 'Pending ({count})',
      'hi': 'बाकी ({count})',
    },
    'portal_filter_completed': {
      'mr': 'पूर्ण ({count})',
      'en': 'Done ({count})',
      'hi': 'पूर्ण ({count})',
    },
    'portal_no_pending_hw': {
      'mr': 'अभिनंदन! कोणताही गृहपाठ बाकी नाही.',
      'en': 'Congratulations! No homework pending.',
      'hi': 'बधाई हो! कोई गृहकार्य बाकी नहीं है।',
    },
    'portal_no_class_hw': {
      'mr': 'या वर्ग व तुकडीसाठी गृहपाठ उपलब्ध नाही.',
      'en': 'No homework available for this class & division.',
      'hi': 'इस कक्षा व वर्ग के लिए गृहकार्य उपलब्ध नहीं है।',
    },
    'portal_done': {
      'mr': 'पूर्ण झाले',
      'en': 'Completed',
      'hi': 'पूर्ण हुआ',
    },
    'portal_pending': {
      'mr': 'बाकी आहे',
      'en': 'Pending',
      'hi': 'बाकी है',
    },
    'portal_due_date': {
      'mr': 'अंतिम तारीख: {date}',
      'en': 'Due Date: {date}',
      'hi': 'अंतिम तिथि: {date}',
    },
    'portal_online_tests_banner': {
      'mr': 'ऑनलाइन सराव चाचण्या',
      'en': 'Online Practice Tests',
      'hi': 'ऑनलाइन अभ्यास परीक्षाएं',
    },
    'portal_online_tests_desc': {
      'mr': 'इयत्तानिहाय वस्तुनिष्ठ चाचण्या सोडवून आपला अभ्यास तपासा आणि गुण मिळवा!',
      'en': 'Solve class-wise objective tests to check your preparation and score marks!',
      'hi': 'कक्षावार वस्तुनिष्ठ परीक्षाएं हल करके अपनी तैयारी जांचें और अंक प्राप्त करें!',
    },
    'portal_active_tests': {
      'mr': 'उपलब्ध ऑनलाइन चाचण्या (Active Tests)',
      'en': 'Available Online Tests',
      'hi': 'उपलब्ध ऑनलाइन परीक्षाएं (Active Tests)',
    },
    'portal_exam_history': {
      'mr': 'मागील परीक्षांचे निकालपत्र (Exam History)',
      'en': 'Previous Exam Results (Exam History)',
      'hi': 'पिछली परीक्षाओं के परिणाम (Exam History)',
    },
    'portal_date_label': {
      'mr': 'दिनांक: {date}',
      'en': 'Date: {date}',
      'hi': 'दिनांक: {date}',
    },
    'portal_marks_badge': {
      'mr': 'गुण: {score}/{total} ({grade})',
      'en': 'Score: {score}/{total} ({grade})',
      'hi': 'अंक: {score}/{total} ({grade})',
    },
    'portal_minutes': {
      'mr': '{min} मिनिटे',
      'en': '{min} mins',
      'hi': '{min} मिनट',
    },
    'portal_questions': {
      'mr': '{count} प्रश्न',
      'en': '{count} Qs',
      'hi': '{count} प्रश्न',
    },
    'portal_marks': {
      'mr': '{marks} गुण',
      'en': '{marks} Marks',
      'hi': '{marks} अंक',
    },
    'portal_retake_test': {
      'mr': 'पुन्हा सराव चाचणी द्या',
      'en': 'Retake Practice Test',
      'hi': 'पुनः अभ्यास परीक्षा दें',
    },
    'portal_start_test': {
      'mr': 'चाचणी सुरू करा (Start Test)',
      'en': 'Start Test',
      'hi': 'परीक्षा शुरू करें (Start Test)',
    },
    'portal_select_student': {
      'mr': 'विद्यार्थी निवडा (Select Student)',
      'en': 'Select Student',
      'hi': 'छात्र चुनें (Select Student)',
    },
    'portal_student_meta': {
      'mr': 'इयत्ता {std} वी ({div}) • हजेरी क्र. {roll} • GR: {gr}',
      'en': 'Std {std} ({div}) • Roll No. {roll} • GR: {gr}',
      'hi': 'कक्षा {std} ({div}) • अनुक्रमांक {roll} • GR: {gr}',
    },

    // Core Teacher & Ebooks Screens
    'students_list_header': {
      'mr': 'विद्यार्थी यादी: {std} तुकडी {div} (सत्र {sem})',
      'en': 'Students List: {std} Div {div} (Sem {sem})',
      'hi': 'छात्र सूची: {std} वर्ग {div} (सत्र {sem})',
    },
    'new_admission_btn': {
      'mr': 'नवीन प्रवेश नोंदणी (New Admission)',
      'en': 'New Admission',
      'hi': 'नया प्रवेश पंजीकरण (New Admission)',
    },
    'select_class_filter': {
      'mr': 'इयत्ता निवडा:',
      'en': 'Select Class:',
      'hi': 'कक्षा चुनें:',
    },
    'search_students_hint': {
      'mr': 'विद्यार्थ्याचे नाव, हजेरी क्र. किंवा जनरल रजि. क्र. (GR No.) शोधा...',
      'en': 'Search by student name, roll no., or GR No....',
      'hi': 'छात्र का नाम, अनुक्रमांक या GR क्र. खोजें...',
    },
    'gender_all': {
      'mr': 'सर्व',
      'en': 'All',
      'hi': 'सभी',
    },
    'gender_boys': {
      'mr': 'मुले',
      'en': 'Boys',
      'hi': 'लड़के',
    },
    'gender_girls': {
      'mr': 'मुली',
      'en': 'Girls',
      'hi': 'लड़कियां',
    },
    'no_students_in_class': {
      'mr': '{std} तुकडी {div} मध्ये विद्यार्थी आढळले नाहीत.',
      'en': 'No students found in {std} Div {div}.',
      'hi': '{std} वर्ग {div} में कोई छात्र नहीं मिला।',
    },
    'add_admission_btn': {
      'mr': 'नवीन विद्यार्थी प्रवेश करा (Add Admission)',
      'en': 'Add Student Admission',
      'hi': 'नया छात्र प्रवेश करें (Add Admission)',
    },
    'col_roll_no': {
      'mr': 'हजेरी क्र.',
      'en': 'Roll No.',
      'hi': 'अनुक्रमांक',
    },
    'col_gr_no': {
      'mr': 'जनरल रजि. (GR)',
      'en': 'GR No.',
      'hi': 'जी.आर. (GR)',
    },
    'col_student_name': {
      'mr': 'विद्यार्थ्याचे पूर्ण नाव (मराठीत)',
      'en': 'Student Full Name',
      'hi': 'छात्र का पूरा नाम',
    },
    'col_father_name': {
      'mr': 'वडिलांचे नाव',
      'en': 'Father Name',
      'hi': 'पिता का नाम',
    },
    'col_mother_name': {
      'mr': 'आईचे नाव',
      'en': 'Mother Name',
      'hi': 'माता का नाम',
    },
    'col_class_div': {
      'mr': 'वर्ग (तुकडी)',
      'en': 'Class (Div)',
      'hi': 'कक्षा (वर्ग)',
    },
    'col_gender': {
      'mr': 'लिंग',
      'en': 'Gender',
      'hi': 'लिंग',
    },
    'col_caste_cat': {
      'mr': 'जात / प्रवर्ग',
      'en': 'Caste / Category',
      'hi': 'जाति / श्रेणी',
    },
    'col_dob': {
      'mr': 'जन्मतारीख',
      'en': 'Date of Birth',
      'hi': 'जन्मतिथि',
    },
    'col_actions': {
      'mr': 'कृती (Actions)',
      'en': 'Actions',
      'hi': 'कार्रवाई (Actions)',
    },
    'marks_entry_header': {
      'mr': 'आकारिक व संकलित गुणनोंद: इ. {std} तुकडी {div} (सत्र {sem})',
      'en': 'Formative & Summative Marks: Std {std} Div {div} (Sem {sem})',
      'hi': 'आकारिक व संकलित अंक: कक्षा {std} वर्ग {div} (सत्र {sem})',
    },
    'save_marks_btn': {
      'mr': 'गुण सेव्ह करा (Save Marks)',
      'en': 'Save Marks',
      'hi': 'अंक सहेजें (Save Marks)',
    },
    'marks_saved_toast': {
      'mr': 'सर्व विद्यार्थ्यांचे गुण यशस्वीरित्या सेव्ह केले!',
      'en': 'Marks saved successfully for all students!',
      'hi': 'सभी छात्रों के अंक सफलतापूर्वक सहेजे गए!',
    },
    'no_students_add_first': {
      'mr': 'या वर्गात विद्यार्थी नाहीत. प्रथम विद्यार्थी यादी नोंदवा.',
      'en': 'No students in this class. Please add students first.',
      'hi': 'इस कक्षा में छात्र नहीं हैं। कृपया पहले छात्र सूची दर्ज करें।',
    },
    'col_student_short_name': {
      'mr': 'विद्यार्थ्याचे नाव',
      'en': 'Student Name',
      'hi': 'छात्र का नाम',
    },
    'col_fe2': {
      'mr': 'FE2 तोंडी\n(20)',
      'en': 'FE2 Oral\n(20)',
      'hi': 'FE2 मौखिक\n(20)',
    },
    'col_fe4': {
      'mr': 'FE4 कृती\n(10)',
      'en': 'FE4 Activity\n(10)',
      'hi': 'FE4 गतिविधि\n(10)',
    },
    'col_fe6': {
      'mr': 'FE6 चाचणी\n(20)',
      'en': 'FE6 Test\n(20)',
      'hi': 'FE6 परीक्षा\n(20)',
    },
    'col_fe7': {
      'mr': 'FE7 स्वाध्याय\n(10)',
      'en': 'FE7 Homework\n(10)',
      'hi': 'FE7 गृहकार्य\n(10)',
    },
    'col_fet': {
      'mr': 'FET आकारिक\n({max})',
      'en': 'FET Formative\n({max})',
      'hi': 'FET आकारिक\n({max})',
    },
    'col_se1': {
      'mr': 'SE1 तोंडी\n(10)',
      'en': 'SE1 Oral\n(10)',
      'hi': 'SE1 मौखिक\n(10)',
    },
    'col_se3': {
      'mr': 'SE3 लेखी\n(20)',
      'en': 'SE3 Written\n(20)',
      'hi': 'SE3 लिखित\n(20)',
    },
    'col_set': {
      'mr': 'SET संकलित\n({max})',
      'en': 'SET Summative\n({max})',
      'hi': 'SET संकलित\n({max})',
    },
    'col_tet': {
      'mr': 'एकूण (TET)\n(100)',
      'en': 'Total (TET)\n(100)',
      'hi': 'कुल (TET)\n(100)',
    },
    'col_pct': {
      'mr': 'टक्केवारी\n(%)',
      'en': 'Percentage\n(%)',
      'hi': 'प्रतिशत\n(%)',
    },
    'col_grade': {
      'mr': 'श्रेणी\n(Grade)',
      'en': 'Grade',
      'hi': 'ग्रेड\n(Grade)',
    },
    'attendance_header': {
      'mr': 'माहेवार विद्यार्थी उपस्थिती: इ. {std} तुकडी {div} ({year})',
      'en': 'Monthly Attendance: Std {std} Div {div} ({year})',
      'hi': 'मासिक छात्र उपस्थिति: कक्षा {std} वर्ग {div} ({year})',
    },
    'save_attendance_btn': {
      'mr': 'हजेरी जतन करा (Save Attendance)',
      'en': 'Save Attendance',
      'hi': 'उपस्थिति सहेजें (Save Attendance)',
    },
    'attendance_saved_toast': {
      'mr': 'विद्यार्थी हजेरी यशस्वीरित्या सेव्ह केली!',
      'en': 'Student attendance saved successfully!',
      'hi': 'छात्र उपस्थिति सफलतापूर्वक सहेजी गई!',
    },
    'no_students_short': {
      'mr': 'या वर्गात विद्यार्थी नाहीत.',
      'en': 'No students in this class.',
      'hi': 'इस कक्षा में छात्र नहीं हैं।',
    },
    'att_sem1_total': {
      'mr': 'सत्र १ एकूण\n(99)',
      'en': 'Sem 1 Total\n(99)',
      'hi': 'सत्र 1 कुल\n(99)',
    },
    'att_sem2_total': {
      'mr': 'सत्र २ एकूण\n(133)',
      'en': 'Sem 2 Total\n(133)',
      'hi': 'सत्र 2 कुल\n(133)',
    },
    'att_yearly_total': {
      'mr': 'वार्षिक एकूण\n(232)',
      'en': 'Yearly Total\n(232)',
      'hi': 'वार्षिक कुल\n(232)',
    },
    'att_pct_col': {
      'mr': 'हजेरी %\n(%)',
      'en': 'Att %\n(%)',
      'hi': 'उपस्थिति %\n(%)',
    },
    'm_jun': {'mr': 'जून\n(12)', 'en': 'Jun\n(12)', 'hi': 'जून\n(12)'},
    'm_jul': {'mr': 'जुलै\n(24)', 'en': 'Jul\n(24)', 'hi': 'जुलाई\n(24)'},
    'm_aug': {'mr': 'ऑगस्ट\n(23)', 'en': 'Aug\n(23)', 'hi': 'अगस्त\n(23)'},
    'm_sep': {'mr': 'सप्टें.\n(22)', 'en': 'Sep\n(22)', 'hi': 'सितं.\n(22)'},
    'm_oct': {'mr': 'ऑक्टो.\n(18)', 'en': 'Oct\n(18)', 'hi': 'अक्टू.\n(18)'},
    'm_nov': {'mr': 'नोव्हें.\n(19)', 'en': 'Nov\n(19)', 'hi': 'नवं.\n(19)'},
    'm_dec': {'mr': 'डिसें.\n(24)', 'en': 'Dec\n(24)', 'hi': 'दिसं.\n(24)'},
    'm_jan': {'mr': 'जाने.\n(24)', 'en': 'Jan\n(24)', 'hi': 'जन.\n(24)'},
    'm_feb': {'mr': 'फेब्रु.\n(22)', 'en': 'Feb\n(22)', 'hi': 'फर.\n(22)'},
    'm_mar': {'mr': 'मार्च\n(24)', 'en': 'Mar\n(24)', 'hi': 'मार्च\n(24)'},
    'm_apr': {'mr': 'एप्रिल\n(20)', 'en': 'Apr\n(20)', 'hi': 'अप्रैल\n(20)'},
    'desc_notes_header': {
      'mr': 'वर्णनात्मक नोंदी: इ. {std} तुकडी {div} (सत्र {sem})',
      'en': 'Descriptive Notes: Std {std} Div {div} (Sem {sem})',
      'hi': 'वर्णनात्मक टिप्पणियां: कक्षा {std} वर्ग {div} (सत्र {sem})',
    },
    'save_notes_btn': {
      'mr': 'नोंदी जतन करा (Save Notes)',
      'en': 'Save Notes',
      'hi': 'टिप्पणियां सहेजें (Save Notes)',
    },
    'notes_saved_toast': {
      'mr': 'वर्णनात्मक नोंदी यशस्वीरित्या जतन केल्या!',
      'en': 'Descriptive notes saved successfully!',
      'hi': 'वर्णनात्मक टिप्पणियां सफलतापूर्वक सहेजी गईं!',
    },
    'select_student_count': {
      'mr': 'विद्यार्थी निवडा ({count})',
      'en': 'Select Student ({count})',
      'hi': 'छात्र चुनें ({count})',
    },
    'ebooks_screen_title': {
      'mr': 'संपूर्ण अभ्यासक्रम व बालभारती ई-बुक्स (इ. १ ते ७ 📚)',
      'en': 'Complete Curriculum & Balbharati E-Books (Std 1–7 📚)',
      'hi': 'संपूर्ण पाठ्यक्रम व बालभारती ई-पुस्तकें (कक्षा 1 से 7 📚)',
    },
    'ebooks_student_title': {
      'mr': 'अभ्यासक्रम व बालभारती ई-बुक्स (इयत्ता {std} 📚)',
      'en': 'Curriculum & Balbharati E-Books (Class {std} 📚)',
      'hi': 'पाठ्यक्रम व बालभारती ई-पुस्तकें (कक्षा {std} 📚)',
    },
    'ebooks_screen_subtitle': {
      'mr': 'महाराष्ट्र राज्य पाठ्यपुस्तक निर्मिती मंडळ (बालभारती), पुणे / SCERT अधिकृत ई-पुस्तके',
      'en': 'Maharashtra State Bureau of Textbook Production (Balbharati), Pune / SCERT Official E-Books',
      'hi': 'महाराष्ट्र राज्य पाठ्यपुस्तक निर्माण मंडल (बालभारती), पुणे / SCERT आधिकारिक ई-पुस्तकें',
    },
    'ebalbharati_portal': {
      'mr': 'ई-बालभारती पोर्टल',
      'en': 'eBalbharati Portal',
      'hi': 'ई-बालभारती पोर्टल',
    },
    'select_class_label': {
      'mr': 'इयत्ता निवडा (Class):',
      'en': 'Select Class:',
      'hi': 'कक्षा चुनें (Class):',
    },
    'your_class_label': {
      'mr': 'तुमची इयत्ता (Your Class):',
      'en': 'Your Class:',
      'hi': 'आपकी कक्षा (Your Class):',
    },
    'no_ebooks_for_class': {
      'mr': 'इयत्ता {std} साठी ई-पुस्तके उपलब्ध नाहीत.',
      'en': 'No e-books available for Standard {std}.',
      'hi': 'कक्षा {std} के लिए ई-पुस्तकें उपलब्ध नहीं हैं।',
    },
    'student_other_class_restricted': {
      'mr': 'तुम्हाला फक्त तुमच्या स्वतःच्या इयत्तेचाच अभ्यासक्रम व साहित्य पाहण्याची परवानगी आहे.',
      'en': 'You are only permitted to access content for your own class.',
      'hi': 'आपको केवल अपनी ही कक्षा की सामग्री देखने की अनुमति है।',
    },
    'ebooks_summary_badge': {
      'mr': 'बालभारती पुणे • {ebooks} ई-बुक्स • {chapters} धडे',
      'en': 'Balbharati Pune • {ebooks} E-Books • {chapters} Chapters',
      'hi': 'बालभारती पुणे • {ebooks} ई-पुस्तकें • {chapters} अध्याय',
    },
    'all_ebooks_pdf': {
      'mr': 'सर्व ई-बुक्स PDF ({count})',
      'en': 'All E-Books PDF ({count})',
      'hi': 'सभी ई-पुस्तकें PDF ({count})',
    },
    'full_syllabus_chapters': {
      'mr': 'संपूर्ण अभ्यासक्रम व धडे ({count})',
      'en': 'Full Syllabus & Chapters ({count})',
      'hi': 'संपूर्ण पाठ्यक्रम व अध्याय ({count})',
    },
    'search_ebooks_hint': {
      'mr': 'विषय, पुस्तक किंवा धडा शोधा...',
      'en': 'Search subject, book, or chapter...',
      'hi': 'विषय, पुस्तक या अध्याय खोजें...',
    },
    'no_ebooks_found': {
      'mr': 'शोधलेला विषय किंवा धडा या इयत्तेत आढळला नाही.',
      'en': 'No matching subject or chapter found in this class.',
      'hi': 'इस कक्षा में खोजा गया विषय या अध्याय नहीं मिला।',
    },
    'settings_teacher_alloc_btn': {
      'mr': 'शिक्षक वर्ग वाटप',
      'en': 'Teacher Allocation',
      'hi': 'शिक्षक कक्षा आवंटन',
    },
    'settings_save_all_btn': {
      'mr': 'सर्व बदल सेव्ह करा (Save All Settings)',
      'en': 'Save All Settings',
      'hi': 'सभी सेटिंग्स सहेजें (Save All Settings)',
    },
    'settings_saved_toast': {
      'mr': 'सर्व सेटिंग्ज व शाळा माहिती यशस्वीरित्या जतन केली!',
      'en': 'All settings & school profile saved successfully!',
      'hi': 'सभी सेटिंग्स व विद्यालय विवरण सफलतापूर्वक सहेजे गए!',
    },
    'settings_superadmin_active': {
      'mr': 'सुपर ॲडमिन मोड सक्रिय',
      'en': 'Superadmin Mode Active',
      'hi': 'सुपर एडमिन मोड सक्रिय',
    },
    'settings_lock_btn': {
      'mr': 'लॉक करा',
      'en': 'Lock',
      'hi': 'लॉक करें',
    },
    'settings_tab_profile': {
      'mr': 'शाळा माहिती (School Profile)',
      'en': 'School Profile',
      'hi': 'विद्यालय विवरण (School Profile)',
    },
    'settings_tab_year_days': {
      'mr': 'शैक्षणिक वर्ष व कामाचे दिवस',
      'en': 'Academic Year & Working Days',
      'hi': 'शैक्षणिक सत्र व कार्य दिवस',
    },
    'settings_tab_cce': {
      'mr': 'CCE भारांश व ९-श्रेणी',
      'en': 'CCE Weightage & 9-Grade Scale',
      'hi': 'CCE भारांश व 9-ग्रेड प्रणाली',
    },
    'settings_tab_branding': {
      'mr': 'ब्रँडिंग व परवाना',
      'en': 'Branding & License',
      'hi': 'ब्रांडिंग व लाइसेंस',
    },
    'settings_tab_backup': {
      'mr': 'बॅकअप व रिसेट',
      'en': 'Backup & Reset',
      'hi': 'बैकअप व रीसेट',
    },
    'month_jun': {'mr': 'जून', 'en': 'June', 'hi': 'जून'},
    'month_jul': {'mr': 'जुलै', 'en': 'July', 'hi': 'जुलाई'},
    'month_aug': {'mr': 'ऑगस्ट', 'en': 'August', 'hi': 'अगस्त'},
    'month_sep': {'mr': 'सप्टेंबर', 'en': 'September', 'hi': 'सितंबर'},
    'month_oct': {'mr': 'ऑक्टोबर', 'en': 'October', 'hi': 'अक्टूबर'},
    'month_nov': {'mr': 'नोव्हेंबर', 'en': 'November', 'hi': 'नवंबर'},
    'month_dec': {'mr': 'डिसेंबर', 'en': 'December', 'hi': 'दिसंबर'},
    'month_jan': {'mr': 'जानेवारी', 'en': 'January', 'hi': 'जनवरी'},
    'month_feb': {'mr': 'फेब्रुवारी', 'en': 'February', 'hi': 'फरवरी'},
    'month_mar': {'mr': 'मार्च', 'en': 'March', 'hi': 'मार्च'},
    'month_apr': {'mr': 'एप्रिल', 'en': 'April', 'hi': 'अप्रैल'},
    'press_again_to_exit': {
      'mr': 'बाहेर पडण्यासाठी पुन्हा बॅक बटण दाबा',
      'en': 'Press back again to exit',
      'hi': 'बाहर निकलने के लिए पुनः बैक दबाएं',
    },
    'tooltip_edit': {'mr': 'बदला (Edit)', 'en': 'Edit', 'hi': 'संपादित करें'},
    'tooltip_lc': {
      'mr': 'शाळा सोडल्याचा दाखला (LC)',
      'en': 'Leaving Certificate (LC)',
      'hi': 'शाला त्याग प्रमाण-पत्र (LC)',
    },
    'tooltip_gr': {
      'mr': 'GR उतारा (Extract)',
      'en': 'GR Extract',
      'hi': 'GR उद्धरण',
    },
    'gender_male': {'mr': 'मुलगा', 'en': 'Boy', 'hi': 'लड़का'},
    'gender_female': {'mr': 'मुलगी', 'en': 'Girl', 'hi': 'लड़की'},
    'student_login_android_only': {
      'mr': 'विद्यार्थी लॉगिन फक्त Android ॲपवर उपलब्ध आहे. कृपया शिक्षक किंवा कर्मचारी खाते वापरा.',
      'en': 'Student login is only available in the Android app. Please use a teacher or staff account.',
      'hi': 'छात्र लॉगिन केवल Android ऐप पर उपलब्ध है। कृपया शिक्षक या कर्मचारी खाते का उपयोग करें।',
    },
  };

  static const Map<String, String> _mrMonthToKey = {
    'जून': 'month_jun',
    'जुलै': 'month_jul',
    'ऑगस्ट': 'month_aug',
    'सप्टेंबर': 'month_sep',
    'ऑक्टोबर': 'month_oct',
    'नोव्हेंबर': 'month_nov',
    'डिसेंबर': 'month_dec',
    'जानेवारी': 'month_jan',
    'फेब्रुवारी': 'month_feb',
    'मार्च': 'month_mar',
    'एप्रिल': 'month_apr',
  };

  /// Translate a stored Marathi month name to the active language
  static String translateMonth(String mrMonth, String langCode) {
    final key = _mrMonthToKey[mrMonth];
    return key == null ? mrMonth : tr(key, langCode);
  }

  static const Map<int, String> _studentMenuKeys = {
    5: 'menu_stu_5',
    6: 'menu_stu_6',
    15: 'menu_stu_15',
    25: 'menu_stu_25',
    27: 'menu_stu_27',
  };

  static const Map<int, String> _staffMenuKeys = {
    0: 'menu_0',
    1: 'menu_1',
    2: 'menu_2',
    3: 'menu_3',
    4: 'menu_4',
    5: 'menu_5',
    6: 'menu_6',
    7: 'menu_7',
    8: 'menu_8',
    9: 'menu_9',
    10: 'menu_10',
    11: 'menu_11',
    12: 'menu_12',
    13: 'menu_13',
    14: 'menu_14',
    15: 'menu_15',
    16: 'menu_16',
    17: 'menu_17',
    18: 'menu_18',
    19: 'menu_19',
    20: 'menu_20',
    21: 'menu_21',
    22: 'menu_22',
    23: 'menu_23',
    24: 'menu_24',
    25: 'menu_25',
    26: 'menu_26',
    27: 'menu_27',
  };

  /// Returns localized sidebar/navigation item label for the given screen index
  static String menuTitle(int index, String langCode, {bool isStudent = false}) {
    if (isStudent) {
      final key = _studentMenuKeys[index] ?? 'menu_stu_15';
      return tr(key, langCode);
    }
    final key = _staffMenuKeys[index] ?? 'menu_0';
    return tr(key, langCode);
  }

  /// Format class label (e.g. "इ. ५ वी" / "Class 5" / "कक्षा 5")
  static String classChipLabel(int std, String langCode) {
    if (langCode == english) return 'Class $std';
    if (langCode == hindi) return 'कक्षा $std';
    switch (std) {
      case 1:
        return 'इयत्ता १ ली';
      case 2:
        return 'इयत्ता २ री';
      case 3:
        return 'इयत्ता ३ री';
      case 4:
        return 'इयत्ता ४ थी';
      case 5:
        return 'इयत्ता ५ वी';
      case 6:
        return 'इयत्ता ६ वी';
      case 7:
        return 'इयत्ता ७ वी';
      default:
        return 'इयत्ता $std वी';
    }
  }

  /// Format parameterized translation string
  static String trParams(
    String key,
    String langCode,
    Map<String, String> params,
  ) {
    var result = tr(key, langCode);
    params.forEach((k, v) {
      result = result.replaceAll('{$k}', v);
    });
    return result;
  }

  /// Returns translated screen title for navigation bar and app bar
  static String screenTitle(int index, String langCode, {bool isStudent = false}) {
    if (isStudent) {
      switch (index) {
        case 5:
          return tr('attendance', langCode);
        case 6:
          return tr('progress_card', langCode);
        case 25:
          return tr('student_id_cards', langCode);
        case 27:
          return tr('ebooks_library', langCode);
        case 15:
        default:
          return tr('student_portal', langCode);
      }
    }

    switch (index) {
      case 0:
        return tr('dashboard', langCode);
      case 1:
        return tr('school_settings', langCode);
      case 2:
        return tr('students_list', langCode);
      case 3:
        return tr('marks_entry', langCode);
      case 4:
        return tr('descriptive_notes', langCode);
      case 5:
        return tr('attendance', langCode);
      case 6:
        return tr('progress_card', langCode);
      case 7:
        return tr('result_gazette', langCode);
      case 8:
        return tr('bonafide_certificate', langCode);
      case 9:
        return tr('leaving_certificate', langCode);
      case 10:
        return tr('general_register', langCode);
      case 11:
        return tr('yearly_class_students', langCode);
      case 12:
        return tr('statistics', langCode);
      case 13:
        return tr('student_promotion', langCode);
      case 14:
        return tr('teacher_allocation', langCode);
      case 15:
        return tr('student_portal', langCode);
      case 16:
        return tr('homework_exam_mgmt', langCode);
      case 17:
        return tr('mdm_management', langCode);
      case 18:
        return tr('free_entitlements', langCode);
      case 19:
        return tr('monthly_attendance_abstract', langCode);
      case 20:
        return tr('smc_management', langCode);
      case 21:
        return tr('dead_stock', langCode);
      case 22:
        return tr('library', langCode);
      case 23:
        return tr('teacher_service', langCode);
      case 24:
        return tr('inward_outward_health', langCode);
      case 25:
        return tr('student_id_cards', langCode);
      case 26:
        return tr('saral_udise_sync', langCode);
      case 27:
        return tr('ebooks_library', langCode);
      default:
        return tr('dashboard', langCode);
    }
  }

  /// Translate a key for the given language code. Defaults to Marathi if not found.
  static String tr(String key, String langCode) {
    final map = _localizedValues[key];
    if (map == null) return key;
    return map[langCode] ?? map[marathi] ?? map.values.first;
  }
}

extension AppTranslationExtension on BuildContext {
  /// Current app language code ('mr', 'en', or 'hi')
  String get appLanguage {
    try {
      return watch<AppStateProvider>().currentLanguage;
    } catch (_) {
      return AppTranslations.marathi;
    }
  }

  /// Convenient helper to get translated string in current app language
  String tr(String key) {
    try {
      final state = watch<AppStateProvider>();
      return AppTranslations.tr(key, state.currentLanguage);
    } catch (_) {
      return AppTranslations.tr(key, AppTranslations.marathi);
    }
  }

  /// Parameterized translation helper in current app language
  String trParams(String key, Map<String, String> params) {
    try {
      final state = watch<AppStateProvider>();
      return AppTranslations.trParams(key, state.currentLanguage, params);
    } catch (_) {
      return AppTranslations.trParams(key, AppTranslations.marathi, params);
    }
  }

  /// Read translation without triggering widget rebuilds (for callbacks)
  String trRead(String key) {
    try {
      final state = read<AppStateProvider>();
      return AppTranslations.tr(key, state.currentLanguage);
    } catch (_) {
      return AppTranslations.tr(key, AppTranslations.marathi);
    }
  }

  /// Parameterized non-listening translation helper (for callbacks)
  String trReadParams(String key, Map<String, String> params) {
    try {
      final state = read<AppStateProvider>();
      return AppTranslations.trParams(key, state.currentLanguage, params);
    } catch (_) {
      return AppTranslations.trParams(key, AppTranslations.marathi, params);
    }
  }
}
