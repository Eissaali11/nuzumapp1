import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('ar'), Locale('en')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final localizations = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    assert(localizations != null, 'AppLocalizations not found in context.');
    return localizations!;
  }

  static Locale resolveLocale(Locale? deviceLocale) {
    if (deviceLocale == null) {
      return const Locale('en');
    }

    for (final locale in supportedLocales) {
      if (locale.languageCode == deviceLocale.languageCode) {
        return locale;
      }
    }

    return const Locale('en');
  }

  bool get _isArabic => locale.languageCode.toLowerCase() == 'ar';

  String _text({required String ar, required String en}) {
    return _isArabic ? ar : en;
  }

  String get appTitle => _text(ar: 'نظم', en: 'NUZUM');
  String get splashBrand => _text(ar: 'نُظم', en: 'NUZUM');
  String get splashTagline =>
      _text(ar: 'إدارة الموظفين الذكية', en: 'Smart employee management');
  String get splashVersion => 'v2.0';
  String get welcomeTitle =>
      _text(ar: 'مرحباً بك في نُظم', en: 'Welcome to NUZUM');
  String get welcomeSubtitle => _text(
    ar: 'منصتك الشاملة لإدارة الحضور والطلبات ومتابعة العمليات من أي مكان',
    en: 'Your all-in-one platform to manage attendance, requests, and operations from anywhere.',
  );
  String get featuresTitle => _text(ar: 'مميزات التطبيق', en: 'App Features');
  String get featuresSubtitle => _text(
    ar: 'اكتشف الأدوات القوية التي ستساعدك على إدارة مهامك اليومية بسهولة واحترافية.',
    en: 'Discover powerful tools that help you manage daily tasks with ease and professionalism.',
  );
  String get featureAttendanceTitle =>
      _text(ar: 'تسجيل الحضور والانصراف', en: 'Attendance Check-in/Out');
  String get featureAttendanceSubtitle => _text(
    ar: 'بلمسة واحدة عبر الموقع الجغرافي',
    en: 'One-tap check-in using location.',
  );
  String get featureRequestsTitle =>
      _text(ar: 'تقديم الطلبات', en: 'Submit Requests');
  String get featureRequestsSubtitle => _text(
    ar: 'سُلف، فواتير، وخدمات غسيل السيارات',
    en: 'Advances, invoices, and vehicle wash services.',
  );
  String get featureVehiclesTitle =>
      _text(ar: 'متابعة المركبات المخصصة', en: 'Track Assigned Vehicles');
  String get featureVehiclesSubtitle => _text(
    ar: 'إدارة ومراقبة حالة المركبات بشكل مباشر',
    en: 'Manage and monitor vehicle status in real time.',
  );
  String get featureFinancialTitle =>
      _text(ar: 'استعراض الكشف المالي', en: 'View Financial Statement');
  String get featureFinancialSubtitle => _text(
    ar: 'تقارير مفصلة عن المصروفات والمستحقات',
    en: 'Detailed reports for expenses and dues.',
  );
  String get startNow => _text(ar: 'ابدأ الآن', en: 'Start Now');
  String get alreadyHaveAccount =>
      _text(ar: 'لديك حساب بالفعل؟', en: 'Already have an account?');
  String get signIn => _text(ar: 'تسجيل الدخول', en: 'Sign in');
  String get next => _text(ar: 'التالي', en: 'Next');
  String get skip => _text(ar: 'تخطي', en: 'Skip');
  String get language => _text(ar: 'اللغة', en: 'Language');
  String get languageSystem => _text(ar: 'لغة الجهاز', en: 'Device language');
  String get languageArabic => _text(ar: 'العربية', en: 'Arabic');
  String get languageEnglish => _text(ar: 'English', en: 'English');
  String get languageSettingsDescription => _text(
    ar: 'اختر لغة التطبيق. يتم تطبيق التغيير فورًا وحفظه للجلسات القادمة.',
    en: 'Choose the app language. Changes apply immediately and are saved for future sessions.',
  );
  String get currentLanguageLabel =>
      _text(ar: 'الاختيار الحالي', en: 'Current selection');
  String get close => _text(ar: 'إغلاق', en: 'Close');
  String get loading => _text(ar: 'جاري التحميل...', en: 'Loading...');
  String get unexpectedError =>
      _text(ar: 'حدث خطأ غير متوقع.', en: 'An unexpected error occurred.');
  String get retry => _text(ar: 'إعادة المحاولة', en: 'Retry');

  String get setupTitle => _text(ar: 'إعداد الاتصال', en: 'Connection Setup');
  String get setupDescription => _text(
    ar: 'أدخل رابط الخادم الصحيح. على محاكي أندرويد استخدم http://10.0.2.2:5000 وعلى الهاتف الحقيقي استخدم عنوان IP الخاص بالكمبيوتر على نفس الشبكة.',
    en: 'Enter a reachable server URL. Use http://10.0.2.2:5000 on Android emulator, or your computer LAN IP on the same network for a physical phone.',
  );
  String get baseUrlLabel => _text(ar: 'Base URL', en: 'Base URL');
  String get baseUrlHint => _text(
    ar: 'مثال: http://10.0.2.2:5000 أو http://192.168.1.10:5000',
    en: 'Example: http://10.0.2.2:5000 or http://192.168.1.10:5000',
  );
  String get saveAndContinue =>
      _text(ar: 'حفظ ومتابعة', en: 'Save and Continue');

  String get loginHeader =>
      _text(ar: 'تسجيل الدخول إلى النظام', en: 'Sign in to the system');
  String get loginSubtitle => _text(
    ar: 'أدخل بيانات الموظف للمتابعة',
    en: 'Enter employee credentials to continue.',
  );
  String get employeeSystemLabel =>
      _text(ar: 'نظام إدارة الموظفين', en: 'Employee Management System');
  String get employeeNumberHint => _text(
    ar: 'مثال: 51647 أو EMP-2024-001',
    en: 'Example: 51647 or EMP-2024-001',
  );
  String get nationalIdHint =>
      _text(ar: 'أدخل رقم الهوية', en: 'Enter national ID');
  String get forgotCredentials =>
      _text(ar: 'هل نسيت بياناتك؟', en: 'Forgot your credentials?');
  String get contactHumanResources =>
      _text(ar: 'تواصل مع الموارد البشرية', en: 'Contact Human Resources');
  String get contactHrSnack => _text(
    ar: 'يرجى التواصل مع الموارد البشرية لاستعادة بيانات الدخول.',
    en: 'Please contact HR to recover your login credentials.',
  );
  String get appVersionRights => _text(
    ar: 'الإصدار 2.4.0 • جميع الحقوق محفوظة',
    en: 'Version 2.4.0 • All rights reserved',
  );
  String get currentServer => _text(ar: 'الخادم الحالي', en: 'Current server');
  String get changeServerUrl =>
      _text(ar: 'تغيير رابط الخادم', en: 'Change server URL');
  String get employeeNumber => _text(ar: 'رقم الموظف', en: 'Employee number');
  String get nationalId => _text(ar: 'رقم الهوية', en: 'National ID');
  String get login => _text(ar: 'دخول', en: 'Sign in');
  String get authenticating =>
      _text(ar: 'جاري التحقق...', en: 'Authenticating...');
  String get loginValidation => _text(
    ar: 'يرجى إدخال رقم الموظف ورقم الهوية.',
    en: 'Please enter employee number and national ID.',
  );

  String get homeTitle => _text(ar: 'الصفحة الرئيسية', en: 'Home');
  String get dashboardUserRole => _text(
    ar: 'مشرف العمليات | قسم اللوجستيات',
    en: 'Operations Supervisor | Logistics',
  );
  String get dashboardAttendanceLabel => _text(ar: 'الحضور', en: 'Attendance');
  String get dashboardVehiclesLabel => _text(ar: 'المركبات', en: 'Vehicles');
  String get dashboardRequestsLabel => _text(ar: 'الطلبات', en: 'Requests');
  String get dashboardSalaryLabel => _text(ar: 'الراتب', en: 'Salary');
  String get dashboardSalaryUnavailable =>
      _text(ar: 'غير متاح', en: 'Unavailable');
  String get trackingStatusTitle =>
      _text(ar: 'حالة التتبع', en: 'Tracking Status');
  String get trackingNoData => _text(
    ar: 'لا توجد بيانات موقع متاحة حالياً.',
    en: 'No location data is currently available.',
  );
  String get trackingNoDataShort => _text(ar: 'لا توجد بيانات', en: 'No data');
  String get trackingConnected => _text(ar: 'متصل', en: 'Connected');
  String get trackingRecentlyActive =>
      _text(ar: 'نشط مؤخراً', en: 'Recently active');
  String get trackingDisconnected => _text(ar: 'غير متصل', en: 'Disconnected');
  String get trackingInactive => _text(ar: 'غير نشط', en: 'Inactive');
  String get trackingLastUpdateLabel =>
      _text(ar: 'آخر تحديث', en: 'Last update');
  String get trackingGeofenceLabel => _text(ar: 'السياج', en: 'Geofence');
  String get trackingVehicleLabel => _text(ar: 'المركبة', en: 'Vehicle');
  String get trackingAccuracyLabel => _text(ar: 'الدقة', en: 'Accuracy');
  String get trackingHistoryCountLabel =>
      _text(ar: 'نقاط السجل', en: 'History points');
  String get trackingMetersSuffix => _text(ar: 'متر', en: 'm');
  String get trackingPageTitle =>
      _text(ar: 'التتبع المباشر', en: 'Live Tracking');
  String get trackingCurrentInfoTitle =>
      _text(ar: 'بيانات الموقع الحالية', en: 'Current Location Details');
  String get trackingCoordinatesLabel =>
      _text(ar: 'الإحداثيات', en: 'Coordinates');
  String get trackingSpeedLabel => _text(ar: 'السرعة', en: 'Speed');
  String get trackingSpeedUnit => _text(ar: 'كم/س', en: 'km/h');
  String get trackingAttendanceTitle =>
      _text(ar: 'الحضور والانصراف', en: 'Attendance & Check-in');
  String get trackingConfirmLocationTitle =>
      _text(ar: 'تأكيد الموقع', en: 'Location Confirmation');
  String get trackingInsideZoneDescription => _text(
    ar: 'أنت الآن ضمن نطاق العمل المحدد. يمكنك البدء في عملية التحضير.',
    en: 'You are inside the assigned work zone. You can start preparation.',
  );
  String get trackingOutsideZoneDescription => _text(
    ar: 'أنت خارج نطاق العمل حالياً. توجه إلى النطاق المحدد لبدء التحضير.',
    en: 'You are currently outside the work zone. Move into the zone to start preparation.',
  );
  String get trackingDistanceToCenterLabel =>
      _text(ar: 'المسافة للمركز', en: 'Distance to center');
  String get trackingDistanceTrendHint => _text(
    ar: 'كلما اقتربت من مقر العمل تنخفض المسافة.',
    en: 'As you get closer to the worksite, the distance decreases.',
  );
  String get trackingEtaLabel => _text(ar: 'وقت الوصول', en: 'ETA');
  String get trackingEtaUnknown => _text(ar: 'غير متاح', en: 'Unavailable');
  String get trackingDefaultWorkplace =>
      _text(ar: 'مقر العمل', en: 'Workplace');
  String get trackingDepartmentLabel => _text(ar: 'القسم', en: 'Department');
  String get trackingWorksiteLabel => _text(ar: 'موقع العمل', en: 'Worksite');
  String get trackingAttendanceStateLabel =>
      _text(ar: 'حالة الحضور', en: 'Attendance status');
  String get trackingAttendanceNotCheckedIn =>
      _text(ar: 'لم يتم تسجيل الحضور بعد', en: 'Not checked in yet');
  String get trackingAttendanceCheckedIn =>
      _text(ar: 'تم تسجيل الحضور', en: 'Checked in');
  String get trackingAttendanceCheckedOut =>
      _text(ar: 'تم تسجيل الحضور والانصراف', en: 'Checked in and out');
  String get trackingStartFaceAttendance =>
      _text(ar: 'بدء بصمة الوجه', en: 'Start Face Check-in');
  String get trackingAlreadyCheckedOut => _text(
    ar: 'تم تسجيل الحضور والانصراف لليوم',
    en: 'Attendance already completed for today',
  );
  String get trackingPreparationStarted => _text(
    ar: 'تم بدء مرحلة التحضير بنجاح.',
    en: 'Preparation phase started successfully.',
  );
  String get trackingAgeLabel => _text(ar: 'العمر الزمني', en: 'Data age');
  String get trackingMinutesSuffix => _text(ar: 'دقيقة', en: 'min');
  String get trackingMapPreviewTitle =>
      _text(ar: 'معاينة الموقع على الخريطة', en: 'Map Preview');
  String get trackingTapToOpenMap =>
      _text(ar: 'اضغط لفتح الخريطة', en: 'Tap to open map');
  String get trackingMapModeNormal => _text(ar: 'عادي', en: 'Map');
  String get trackingMapModeSatellite =>
      _text(ar: 'قمر صناعي', en: 'Satellite');
  String get trackingInsideGeofence =>
      _text(ar: 'داخل النطاق', en: 'Inside geofence');
  String get trackingOutsideGeofence =>
      _text(ar: 'خارج النطاق', en: 'Outside geofence');
  String get trackingDistanceToGeofenceLabel =>
      _text(ar: 'المسافة إلى النطاق', en: 'Distance to geofence');
  String get trackingGeofenceRadiusLabel =>
      _text(ar: 'نصف قطر النطاق', en: 'Geofence radius');
  String get trackingHistoryTimelineTitle =>
      _text(ar: 'السجل الزمني للحركة', en: 'Movement Timeline');
  String get trackingNoHistory =>
      _text(ar: 'لا توجد نقاط حركة حديثة.', en: 'No recent movement points.');
  String get trackingCopyMapLink =>
      _text(ar: 'نسخ رابط الخريطة', en: 'Copy Map Link');
  String get trackingMapLinkCopied =>
      _text(ar: 'تم نسخ رابط الخريطة', en: 'Map link copied');
  String get trackingRangeTitle => _text(ar: 'الفترة', en: 'Range');
  String get trackingRangeOneHour => _text(ar: '1 ساعة', en: '1 hour');
  String get trackingRangeSixHours => _text(ar: '6 ساعات', en: '6 hours');
  String get trackingRangeOneDay => _text(ar: '24 ساعة', en: '24 hours');
  String get trackingActionsTitle =>
      _text(ar: 'إجراءات التتبع', en: 'Tracking Actions');
  String get trackingOpenInMaps =>
      _text(ar: 'فتح في الخرائط', en: 'Open in Maps');
  String get trackingCopyCoordinates =>
      _text(ar: 'نسخ الإحداثيات', en: 'Copy Coordinates');
  String get trackingCoordinatesCopied =>
      _text(ar: 'تم نسخ الإحداثيات', en: 'Coordinates copied');
  String get trackingViewDetails =>
      _text(ar: 'عرض صفحة التتبع', en: 'Open Tracking Page');
  String get quickAccessTitle => _text(ar: 'الوصول السريع', en: 'Quick Access');
  String get actionCheckIn =>
      _text(ar: 'تسجيل الحضور', en: 'Attendance Check-In');
  String get actionCheckOut =>
      _text(ar: 'تسجيل الانصراف', en: 'Attendance Check-Out');
  String get actionNewRequest => _text(ar: 'طلب جديد', en: 'New Request');
  String get actionSalaryAdvance =>
      _text(ar: 'طلب سُلفة', en: 'Salary Advance');
  String get actionVehicleWash => _text(ar: 'غسيل سيارة', en: 'Vehicle Wash');
  String get recentRequestsTitle =>
      _text(ar: 'أحدث الطلبات', en: 'Recent Requests');
  String get viewAll => _text(ar: 'عرض الكل', en: 'View all');
  String get requestAnnualLeave => _text(ar: 'إجازة سنوية', en: 'Annual Leave');
  String get requestCustody => _text(ar: 'طلب عهدة', en: 'Custody Request');
  String get requestIncident => _text(ar: 'بلاغ حادث', en: 'Accident Report');
  String get statusPending => _text(ar: 'قيد المراجعة', en: 'Pending');
  String get statusApproved => _text(ar: 'مقبول', en: 'Approved');
  String get statusRejected => _text(ar: 'مرفوض', en: 'Rejected');
  String get bottomNavHome => _text(ar: 'الرئيسية', en: 'Home');
  String get bottomNavAttendance => _text(ar: 'الحضور', en: 'Attendance');
  String get bottomNavRequests => _text(ar: 'الطلبات', en: 'Requests');
  String get bottomNavVehicles => _text(ar: 'المركبات', en: 'Vehicles');
  String get bottomNavAccount => _text(ar: 'حسابي', en: 'Profile');
  String get logout => _text(ar: 'تسجيل الخروج', en: 'Logout');
  String get noDataTitle => _text(ar: 'لا توجد بيانات بعد', en: 'No data yet');
  String get noDataSubtitle => _text(
    ar: 'اسحب للأسفل للتحديث أو تحقق من صلاحيات الحساب.',
    en: 'Pull to refresh or check account permissions.',
  );
  String get employees => _text(ar: 'الموظفون', en: 'Employees');
  String get vehicles => _text(ar: 'المركبات', en: 'Vehicles');
  String get todayAttendance => _text(ar: 'حضور اليوم', en: 'Today attendance');
  String get pendingOperations =>
      _text(ar: 'العمليات المعلقة', en: 'Pending operations');
  String get refreshData => _text(ar: 'تحديث البيانات', en: 'Refresh data');
  String get updatingData =>
      _text(ar: 'جاري تحديث البيانات...', en: 'Updating data...');
  String get quickOverview =>
      _text(ar: 'ملخص فوري لحالة النظام', en: 'Quick system overview');
  String welcomeUser(String name) =>
      _text(ar: 'مرحبا $name', en: 'Welcome, $name');
  String get defaultUserName => _text(ar: 'مستخدم', en: 'User');
  String get comingSoonSuffix => _text(ar: 'قريباً', en: 'Coming soon');
  String get notificationsTitle => _text(ar: 'الإشعارات', en: 'Notifications');
  String get markAllRead =>
      _text(ar: 'تحديد الكل كمقروء', en: 'Mark all as read');
  String get markAllReadDone =>
      _text(ar: 'تم تحديد الكل كمقروء', en: 'All notifications marked as read');
  String get last24Hours => _text(ar: 'آخر ٢٤ ساعة', en: 'Last 24 hours');
  String notificationsCountLabel(int count) =>
      _text(ar: '$count إشعارات جديدة', en: '$count new notifications');
  String get noNewNotificationsTitle =>
      _text(ar: 'لا توجد إشعارات جديدة', en: 'No new notifications');
  String get noNewNotificationsSubtitle => _text(
    ar: 'أنت مطلع على كل شيء حالياً. استمتع بيومك!',
    en: 'You are all caught up. Have a great day!',
  );
  String get reachableViaHome =>
      _text(ar: 'يمكن الوصول عبر الرئيسية', en: 'Accessible from Home');
  String welcomeDashboardUser(String name) =>
      _text(ar: 'مرحباً، $name 👋', en: 'Hello, $name 👋');

  String get attendanceDetailsTitle =>
      _text(ar: 'الحضور والغياب', en: 'Attendance Details');
  String get attendanceLoadFailed => _text(
    ar: 'تعذر تحميل بيانات الحضور حالياً.',
    en: 'Unable to load attendance data right now.',
  );
  String get attendanceLoadFailedShort => _text(
    ar: 'تعذر تحميل بيانات الحضور',
    en: 'Unable to load attendance data',
  );
  String get attendanceCheckedInOutToday => _text(
    ar: 'تم تسجيل الحضور والانصراف اليوم',
    en: 'Checked in and out today',
  );
  String get attendanceCurrentlyAtWork =>
      _text(ar: 'أنت حالياً في العمل', en: 'You are currently at work');
  String get attendanceNotCheckedInToday => _text(
    ar: 'لم يتم تسجيل الحضور اليوم',
    en: 'Attendance has not been recorded today',
  );
  String get attendanceCheckInOutLabel =>
      _text(ar: 'حضور/انصراف', en: 'Check-in/out');
  String get attendanceOpenCheckPage =>
      _text(ar: 'فتح صفحة الحضور والانصراف', en: 'Open attendance page');
  String attendanceLastCheckIn(String value) =>
      _text(ar: 'آخر تسجيل دخول: $value', en: 'Last check-in: $value');
  String attendanceMonthStatsTitle(String monthName) =>
      _text(ar: 'إحصائيات شهر $monthName', en: '$monthName statistics');
  String get attendanceMonthlyReportSubtitle => _text(
    ar: 'تقرير الحضور والغياب الشهري',
    en: 'Monthly attendance and absence report',
  );
  String get attendancePresent => _text(ar: 'حاضر', en: 'Present');
  String get attendanceAbsent => _text(ar: 'غياب', en: 'Absent');
  String get attendanceLeave => _text(ar: 'إجازة', en: 'Leave');
  String get attendanceLate => _text(ar: 'تأخير', en: 'Late');
  String get attendanceRecentLogTitle =>
      _text(ar: 'سجل الحركات الأخير', en: 'Recent activity log');
  String get attendanceNoMonthRecords => _text(
    ar: 'لا توجد سجلات حضور لهذا الشهر',
    en: 'No attendance records for this month',
  );
  String get attendanceOtherStatus =>
      _text(ar: 'حالة أخرى', en: 'Other status');
  String attendanceHours(String value) =>
      _text(ar: '$value ساعة', en: '$value h');
  String get attendanceLegendLeaveHoliday =>
      _text(ar: 'إجازة/عطلة', en: 'Leave/Holiday');
  String get attendanceAm => _text(ar: 'ص', en: 'AM');
  String get attendancePm => _text(ar: 'م', en: 'PM');
  String get marchShort => _text(ar: 'مارس', en: 'Mar');

  String monthName(int month) {
    const ar = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    const en = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    if (month < 1 || month > 12) return '';
    return _isArabic ? ar[month - 1] : en[month - 1];
  }

  String weekdayName(int weekday) {
    const ar = [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    const en = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    if (weekday < 1 || weekday > 7) return '';
    return _isArabic ? ar[weekday - 1] : en[weekday - 1];
  }

  String digits(String value) {
    if (!_isArabic) return value;
    const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var output = value;
    for (var i = 0; i < western.length; i++) {
      output = output.replaceAll(western[i], arabic[i]);
    }
    return output;
  }

  // Face scan
  String get faceScanTitle => _text(ar: 'بصمة الوجه', en: 'Face Verification');
  String get faceScanInstruction => _text(
    ar: 'يرجى وضع وجهك داخل الإطار والتأكد من وجود إضاءة كافية',
    en: 'Please place your face inside the frame and ensure adequate lighting',
  );
  String get faceScanReady => _text(ar: 'جاهز للمسح', en: 'Ready to scan');
  String get faceScanCapturing =>
      _text(ar: 'جاري التقاط الصورة...', en: 'Capturing photo...');
  String get faceScanCameraError => _text(
    ar: 'لم يتم العثور على الكاميرا أو تم رفض الصلاحية',
    en: 'Camera not found or permission denied',
  );
  String get faceScanCancel => _text(ar: 'إلغاء', en: 'Cancel');
  String get faceEnrollCta =>
      _text(ar: 'سجّل بصمة وجهك', en: 'Enroll your face');
  String get faceEnrollSubtitle => _text(
    ar: 'مطلوب لتسجيل الحضور بالكاميرا',
    en: 'Required for camera attendance check-in',
  );

  // ── Requests ─────────────────────────────────────────────────────────────
  String get requestsTitle => _text(ar: 'الطلبات', en: 'Requests');
  String get requestsSearchDev =>
      _text(ar: 'ميزة البحث قيد التطوير', en: 'Search is under development');
  String get requestsMoreSoon =>
      _text(ar: 'خيارات إضافية قريباً', en: 'More options coming soon');
  String get requestsTabAll => _text(ar: 'الكل', en: 'All');
  String get requestsTabPending => _text(ar: 'معلق', en: 'Pending');
  String get requestsTabApproved => _text(ar: 'مقبول', en: 'Approved');
  String get requestsTabRejected => _text(ar: 'مرفوض', en: 'Rejected');
  String get filterByType => _text(ar: 'بالنوع', en: 'By type');
  String get filterByDate => _text(ar: 'بالتاريخ', en: 'By date');
  String get filterNewest => _text(ar: 'الأحدث', en: 'Newest');
  String get filterOldest => _text(ar: 'الأقدم', en: 'Oldest');
  String get filterThisWeek => _text(ar: 'هذا الأسبوع', en: 'This week');
  String get filterThisMonth => _text(ar: 'هذا الشهر', en: 'This month');
  String get filterLast3Months => _text(ar: 'آخر 3 أشهر', en: 'Last 3 months');
  String get filterByTypeTitle =>
      _text(ar: 'تصفية حسب النوع', en: 'Filter by type');
  String get filterByDateTitle =>
      _text(ar: 'تصفية حسب التاريخ', en: 'Filter by date');
  String get requestTypeAdvancePayment =>
      _text(ar: 'سلفة مالية', en: 'Advance payment');
  String get requestTypeInvoice => _text(ar: 'فاتورة', en: 'Invoice');
  String get requestTypeCarWash => _text(ar: 'غسيل سيارة', en: 'Car wash');
  String get requestTypeInspection => _text(ar: 'فحص وتوثيق', en: 'Inspection');
  String get requestsNoMatch =>
      _text(ar: 'لا توجد طلبات مطابقة', en: 'No matching requests');
  String get requestsLoadError => _text(
    ar: 'تعذر تحميل الطلبات من النظام حالياً',
    en: 'Unable to load requests right now',
  );
  String get requestsNoVehicle => _text(
    ar: 'لا توجد مركبة مرتبطة بحسابك حالياً لتنفيذ هذا الطلب',
    en: 'No vehicle is linked to your account for this request',
  );
  String get requestTypeFinancialAdvance =>
      _text(ar: 'سُلفة مالية', en: 'Financial advance');
  String get requestTypePurchaseInvoice =>
      _text(ar: 'فاتورة مشتريات', en: 'Purchase invoice');
  String get requestTypeCarWashSheet => _text(ar: 'غسيل سيارة', en: 'Car wash');
  String get requestTypeCarInspection =>
      _text(ar: 'فحص سيارة', en: 'Car inspection');
  String get requestTypeGeneralRequest =>
      _text(ar: 'طلب عام', en: 'General request');
  String get requestTypeLeaveSheet => _text(ar: 'إجازة', en: 'Leave');
  String get requestTypeSheetTitle =>
      _text(ar: 'اختر نوع الطلب', en: 'Choose request type');
  String get cancel => _text(ar: 'إلغاء', en: 'Cancel');
  String get sendRequest => _text(ar: 'إرسال الطلب', en: 'Submit request');
  // Leave form
  String get leaveRequestTitle => _text(ar: 'طلب إجازة', en: 'Leave Request');
  String get leaveTypeLabel => _text(ar: 'نوع الإجازة', en: 'Leave type');
  String get leaveStartDate => _text(ar: 'تاريخ البداية', en: 'Start date');
  String get leaveEndDate => _text(ar: 'تاريخ النهاية', en: 'End date');
  String get leaveReasonLabel => _text(ar: 'سبب الإجازة', en: 'Leave reason');
  String get leaveReasonRequired =>
      _text(ar: 'يرجى إدخال سبب الإجازة', en: 'Please enter the leave reason');
  String get leaveDatesRequired => _text(
    ar: 'يرجى اختيار تاريخ البداية والنهاية',
    en: 'Please select start and end dates',
  );
  String get leaveEndBeforeStart => _text(
    ar: 'تاريخ النهاية يجب أن يكون بعد تاريخ البداية',
    en: 'End date must be after start date',
  );
  String get leaveTypeAnnual => _text(ar: 'سنوية', en: 'Annual');
  String get leaveTypeSick => _text(ar: 'مرضية', en: 'Sick');
  String get leaveTypeEmergency => _text(ar: 'طارئة', en: 'Emergency');
  // Advance payment form
  String get advancePaymentTitle =>
      _text(ar: 'طلب سلفة مالية', en: 'Financial Advance Request');
  String get advanceAmountLabel =>
      _text(ar: 'المبلغ المطلوب (ر.س)', en: 'Requested amount (SAR)');
  String get advanceAmountRequired =>
      _text(ar: 'يرجى إدخال المبلغ', en: 'Please enter the amount');
  String get advanceAmountInvalid =>
      _text(ar: 'يرجى إدخال مبلغ صحيح', en: 'Please enter a valid amount');
  String get advanceReasonLabel =>
      _text(ar: 'سبب السلفة', en: 'Advance reason');
  String get advanceReasonRequired =>
      _text(ar: 'يرجى إدخال سبب السلفة', en: 'Please enter the advance reason');
  String get advanceInstallmentsLabel =>
      _text(ar: 'عدد الأقساط (اختياري)', en: 'Installments (optional)');
  String get advanceNoInstallments =>
      _text(ar: 'بدون أقساط', en: 'No installments');
  String advanceMonthsLabel(int n) =>
      _text(ar: '$n شهر', en: '$n month${n > 1 ? 's' : ''}');
  // Invoice form
  String get invoiceRequestTitle =>
      _text(ar: 'طلب فاتورة مشتريات', en: 'Purchase Invoice Request');
  String get invoiceAmountLabel =>
      _text(ar: 'مبلغ الفاتورة (ر.س)', en: 'Invoice amount (SAR)');
  String get invoiceVendorLabel =>
      _text(ar: 'اسم المورد / البائع (اختياري)', en: 'Vendor name (optional)');
  String get invoiceDateLabel =>
      _text(ar: 'تاريخ الفاتورة (اختياري)', en: 'Invoice date (optional)');
  String get invoiceDescLabel => _text(
    ar: 'ملاحظات / وصف المشتريات (اختياري)',
    en: 'Notes / purchase description (optional)',
  );
  String get invoiceAttachLabel => _text(
    ar: 'إرفاق صورة الفاتورة أو ملف PDF (إلزامي)',
    en: 'Attach invoice image or PDF (required)',
  );
  String invoiceAttachSelected(String name) =>
      _text(ar: 'تم اختيار: $name', en: 'Selected: $name');
  String get invoiceAttachRequired => _text(
    ar: 'يرجى إرفاق صورة الفاتورة أو ملف PDF قبل الإرسال',
    en: 'Please attach invoice image or PDF before submitting',
  );
  String get invoiceFileError => _text(
    ar: 'تعذر قراءة الملف المحدد. حاول اختيار ملف آخر',
    en: 'Could not read the selected file. Try another file.',
  );
  // General request form
  String get generalRequestTitle => _text(ar: 'طلب عام', en: 'General Request');
  String get generalSubjectLabel =>
      _text(ar: 'موضوع الطلب', en: 'Request subject');
  String get generalSubjectRequired => _text(
    ar: 'يرجى إدخال موضوع الطلب',
    en: 'Please enter the request subject',
  );
  String get generalDetailsLabel =>
      _text(ar: 'تفاصيل الطلب', en: 'Request details');
  String get generalDetailsRequired => _text(
    ar: 'يرجى إدخال تفاصيل الطلب',
    en: 'Please enter the request details',
  );

  // ── Vehicles ─────────────────────────────────────────────────────────────
  String get vehiclesMyAssigned =>
      _text(ar: 'مركباتي المخصصة', en: 'My Assigned Vehicles');
  String get vehiclesRecentOps =>
      _text(ar: 'آخر العمليات', en: 'Recent Operations');
  String get vehiclesNoAssigned =>
      _text(ar: 'لا توجد مركبات مخصصة حالياً', en: 'No assigned vehicles');
  String get vehiclesNoOps =>
      _text(ar: 'لا توجد عمليات حديثة', en: 'No recent operations');
  String get vehicleLoadError => _text(
    ar: 'تعذر تحميل بيانات المركبات حالياً.',
    en: 'Unable to load vehicle data right now.',
  );
  String get vehicleNoCurrentVehicle => _text(
    ar: 'لا توجد مركبة حالية مرتبطة بحسابك.',
    en: 'No current vehicle linked to your account.',
  );
  String get vehicleStatusAvailable => _text(ar: 'متوفرة', en: 'Available');
  String get vehicleStatusInWorkshop =>
      _text(ar: 'في الصيانة', en: 'In Workshop');
  String get vehicleStatusOutOfService =>
      _text(ar: 'خارج الخدمة', en: 'Out of Service');
  String get vehicleStatusActive => _text(ar: 'نشطة', en: 'Active');
  String get vehicleStatusInProject =>
      _text(ar: 'في المشروع', en: 'In Project');
  String get vehicleOpPickup => _text(ar: 'استلام مركبة', en: 'Vehicle Pickup');
  String get vehicleOpDelivery =>
      _text(ar: 'تسليم مركبة', en: 'Vehicle Delivery');
  String get vehicleOpGeneral =>
      _text(ar: 'عملية مركبة', en: 'Vehicle Operation');
  String get vehicleOpCompleted => _text(ar: 'مكتمل', en: 'Completed');
  String get vehicleDateUnavailable =>
      _text(ar: 'غير متوفر', en: 'Not available');
  String get vehicleLastTrip => _text(ar: 'آخر رحلة', en: 'Last trip');
  String get vehicleCountLabel => _text(ar: 'المركبات', en: 'Vehicles');
  String get vehicleMaintenanceLabel => _text(ar: 'الصيانة', en: 'Maintenance');
  String get vehiclePdfError =>
      _text(ar: 'تعذر فتح ملف PDF', en: 'Could not open PDF');
  String get vehicleActionInspect => _text(ar: 'طلب فحص', en: 'Inspection');
  String get vehicleActionWash => _text(ar: 'طلب غسيل', en: 'Wash request');
  String get vehicleActionFault => _text(ar: 'بلاغ عطل', en: 'Fault report');
  String get vehicleRetry => _text(ar: 'إعادة المحاولة', en: 'Retry');
  // Vehicle details
  String get vehicleDetailsTitle =>
      _text(ar: 'تفاصيل المركبة', en: 'Vehicle Details');
  String get vehicleDetailsMore => _text(ar: 'المزيد', en: 'More');
  String get vehicleDefaultSubtitle =>
      _text(ar: 'مركبة مخصصة', en: 'Assigned vehicle');
  String get vehiclePlateLabel => _text(ar: 'لوحة', en: 'Plate');
  String get vehicleOpCount =>
      _text(ar: 'عدد العمليات', en: 'Operations count');
  String get vehicleOpCountSuffix => _text(ar: 'عملية', en: 'ops');
  String get vehicleCurrentStatus =>
      _text(ar: 'حالة المركبة', en: 'Vehicle status');
  String get vehicleLastOpLabel =>
      _text(ar: 'آخر عملية مسجلة', en: 'Last recorded operation');
  String get vehicleLiveRecord => _text(ar: 'سجل مباشر', en: 'Live record');
  String get vehicleQuickServices =>
      _text(ar: 'الخدمات السريعة', en: 'Quick Services');
  String get vehicleServiceWash => _text(ar: 'طلب غسيل', en: 'Wash request');
  String get vehicleServiceMaintenance =>
      _text(ar: 'طلب صيانة', en: 'Maintenance');
  String get vehicleServiceFault => _text(ar: 'بلاغ عطل', en: 'Fault report');
  String get vehicleServiceAccident =>
      _text(ar: 'بلاغ حادث', en: 'Accident report');
  String get vehicleLastOpsTitle =>
      _text(ar: 'آخر عمليات المركبة', en: 'Recent Vehicle Operations');
  String get vehicleNoOpsDetail => _text(
    ar: 'لا توجد عمليات لهذه المركبة حالياً.',
    en: 'No operations for this vehicle currently.',
  );

  // ── Account ───────────────────────────────────────────────────────────────
  String get accountWorkDataTitle =>
      _text(ar: 'البيانات الوظيفية', en: 'Work Information');
  String get accountContactTitle =>
      _text(ar: 'بيانات التواصل', en: 'Contact Information');
  String get accountDeptLabel => _text(ar: 'القسم', en: 'Department');
  String get accountDeptValue =>
      _text(ar: 'اللوجستيات والنقل', en: 'Logistics & Transport');
  String get accountHireDateLabel =>
      _text(ar: 'تاريخ التعيين', en: 'Hire Date');
  String get accountHireDateValue =>
      _text(ar: '١ يناير ٢٠٢٢', en: 'January 1, 2022');
  String get accountContractLabel =>
      _text(ar: 'نوع العقد', en: 'Contract Type');
  String get accountContractValue => _text(ar: 'دوام كامل', en: 'Full-time');
  String get accountEntityLabel => _text(ar: 'الجهة', en: 'Entity');
  String get accountEntityValue =>
      _text(ar: 'شركة النظم التشغيلية', en: 'Nuzum Operations Co.');
  String get accountPhoneLabel => _text(ar: 'رقم الجوال', en: 'Phone');
  String get accountEmailLabel => _text(ar: 'البريد الإلكتروني', en: 'Email');
  String get accountFinancialStatement =>
      _text(ar: 'الكشف المالي', en: 'Financial Statement');
  String get accountChangePassword =>
      _text(ar: 'تغيير كلمة المرور', en: 'Change Password');
  String get accountSupport =>
      _text(ar: 'الدعم الفني', en: 'Technical Support');
  String get comingSoonShort => _text(ar: 'قريباً', en: 'Coming soon');

  // ── Account Settings ─────────────────────────────────────────────────────
  String get settingsAnnualPerformance =>
      _text(ar: 'الأداء السنوي:', en: 'Annual Performance:');
  String get settingsOfficialDocs =>
      _text(ar: 'الوثائق الرسمية', en: 'Official Documents');
  String get settingsIdentityDoc =>
      _text(ar: 'هوية مقيم / إقامة', en: 'Resident ID / Iqama');
  String get settingsLicenseDoc =>
      _text(ar: 'رخصة القيادة', en: "Driver's License");
  String get settingsPassportDoc => _text(ar: 'جواز السفر', en: 'Passport');
  String get settingsExpiryLabel =>
      _text(ar: 'تاريخ الانتهاء', en: 'Expiry Date');
  String get settingsUploadFile => _text(ar: 'رفع ملف', en: 'Upload file');
  String get settingsFileSelected => _text(ar: 'تم الاختيار', en: 'Selected');
  String get settingsPersonalData =>
      _text(ar: 'البيانات الشخصية', en: 'Personal Data');
  String get settingsAbsherPhone =>
      _text(ar: 'رقم جوال أبشر', en: 'Absher Phone');
  String get settingsBirthDate =>
      _text(ar: 'تاريخ الميلاد', en: 'Date of Birth');
  String get settingsWorkPhone => _text(ar: 'رقم جوال العمل', en: 'Work Phone');
  String get settingsResidenceTitle =>
      _text(ar: 'تفاصيل السكن', en: 'Residence Details');
  String get settingsMapLink =>
      _text(ar: 'موقع السكن (رابط الخريطة)', en: 'Home Location (map link)');
  String get settingsHousingPhoto =>
      _text(ar: 'صورة السكن', en: 'Housing Photo');
  String get settingsAddPhoto => _text(ar: 'إضافة صورة', en: 'Add photo');
  String get settingsResidenceNotes =>
      _text(ar: 'تفاصيل إضافية للسكن', en: 'Additional Residence Details');
  String get settingsResidenceHint => _text(
    ar: 'رقم الشقة، المبنى، علامات مميزة...',
    en: 'Apt #, building, landmarks...',
  );
  String get settingsSaveChanges =>
      _text(ar: 'حفظ التعديلات', en: 'Save Changes');
  String get settingsSaving => _text(ar: 'جاري الحفظ...', en: 'Saving...');
  String get settingsSaveSuccess =>
      _text(ar: 'تم حفظ البيانات بنجاح', en: 'Data saved successfully');
  String get settingsSaveError =>
      _text(ar: 'حدث خطأ أثناء الحفظ', en: 'An error occurred while saving');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
