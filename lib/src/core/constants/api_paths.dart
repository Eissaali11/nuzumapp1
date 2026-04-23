class ApiPaths {
  const ApiPaths._();

  static const String mobileManifest = '/api/v2/documents/health';
  static const String mobileAuthLogin = '/api/v1/auth/login';
  static const String mobileAuthRefresh = '/api/v1/auth/refresh';
  static const String mobileAuthMe = '/api/v1/employee/complete-profile';
  static const String mobileDashboard = '/api/v1/employee/complete-profile';
  static const String mobileEmployeeTracking = '/api/v1/employee/tracking';
  static const String mobileAttendanceToday = '/api/v1/attendance/today';
  static const String mobileAttendanceCheckIn = '/api/v1/attendance/check-in';
  static const String mobileAttendanceCheckOut = '/api/v1/attendance/check-out';
  static const String mobileAttendanceLocationPing =
      '/api/v1/attendance/location-ping';
  static const String mobileEmployeeAccount = '/api/v1/employee/account';
  static const String mobileEmployeeAccountUpdate =
      '/api/v1/employee/account/update';

  static const String mobileEmployeeRequests = '/api/v1/requests';
  static const String mobileCreateCarWashRequest =
      '/api/v1/requests/create-car-wash';
  static const String mobileCreateCarInspectionRequest =
      '/api/v1/requests/create-car-inspection';
  static const String mobileAccidentReportSubmit =
      '/api/v1/accident-reports/submit';

  // بصمة الوجه — Face Enrollment & Verification
  static const String mobileFaceEnroll = '/api/v1/attendance/face/enroll';
  static const String mobileFaceStatus = '/api/v1/attendance/face/status';
}
