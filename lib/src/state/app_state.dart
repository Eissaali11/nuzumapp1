import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../core/config/app_config.dart';
import '../core/constants/api_paths.dart';
import '../core/location/device_location_service.dart';
import '../core/localization/app_locale_mode.dart';
import '../core/localization/locale_text.dart';
import '../core/network/api_client.dart';
import '../core/network/network_exceptions.dart';
import '../core/storage/secure_storage_service.dart';
import '../features/attendance/data/attendance_api.dart'
    show AttendanceApi, FaceEnrollmentStatus, FaceEnrollResult;
import '../features/attendance/models/attendance_details_data.dart';
import '../features/attendance/models/attendance_today_status.dart';
import '../features/auth/data/auth_api.dart';
import '../features/auth/models/auth_tokens.dart';
import '../features/auth/models/user_profile.dart';
import '../features/account/data/account_api.dart';
import '../features/account/models/account_profile.dart';
import '../features/dashboard/data/dashboard_api.dart';
import '../features/dashboard/models/dashboard_summary.dart';
import '../features/dashboard/models/employee_tracking_summary.dart';
import '../features/requests/data/requests_api.dart';
import '../features/requests/models/employee_request_summary.dart';
import '../features/vehicles/data/vehicles_api.dart';
import '../features/vehicles/models/vehicles_overview.dart';

enum AppFlow {
  setup,
  loading,
  onboarding,
  unauthenticated,
  authenticated,
  error,
}

class AppState extends ChangeNotifier {
  AppState({SecureStorageService? storage})
    : _storage = storage ?? const SecureStorageService();

  static const _minimumSplashDuration = Duration(milliseconds: 2500);

  final SecureStorageService _storage;
  final DeviceLocationService _locationService = DeviceLocationService();

  bool _initialized = false;
  bool _busy = false;
  bool _editingBaseUrl = false;
  bool _onboardingPending = true;
  String? _error;
  AppLocaleMode _localeMode = AppLocaleMode.system;

  String _baseUrl = AppConfig.defaultBaseUrl;
  AuthTokens? _tokens;
  UserProfile? _profile;
  DashboardSummary? _dashboard;
  EmployeeTrackingSummary? _tracking;
  AccountProfile? _accountProfile;
  VehiclesOverview? _vehiclesOverview;
  AttendanceTodayStatus? _todayAttendance;
  AttendanceDetailsData? _attendanceDetails;
  FaceEnrollmentStatus? _faceEnrollmentStatus;

  ApiClient? _client;
  AuthApi? _authApi;
  DashboardApi? _dashboardApi;
  AccountApi? _accountApi;
  VehiclesApi? _vehiclesApi;
  RequestsApi? _requestsApi;
  AttendanceApi? _attendanceApi;

  bool get initialized => _initialized;
  bool get busy => _busy;
  bool get editingBaseUrl => _editingBaseUrl;
  String? get error => _error;
  String get baseUrl => _baseUrl;
  AppLocaleMode get localeMode => _localeMode;
  Locale? get selectedLocale => appLocaleForMode(_localeMode);
  UserProfile? get profile => _profile;
  DashboardSummary? get dashboard => _dashboard;
  EmployeeTrackingSummary? get tracking => _tracking;
  AccountProfile? get accountProfile => _accountProfile;
  VehiclesOverview? get vehiclesOverview => _vehiclesOverview;
  AttendanceTodayStatus? get todayAttendance => _todayAttendance;
  AttendanceDetailsData? get attendanceDetails => _attendanceDetails;
  FaceEnrollmentStatus? get faceEnrollmentStatus => _faceEnrollmentStatus;
  bool get isFaceEnrolled => _faceEnrollmentStatus?.isEnrolled ?? false;
  String? get setupError =>
      (_baseUrl.isEmpty || _editingBaseUrl) ? _error : null;
  String? get authError =>
      _baseUrl.isNotEmpty && _tokens == null ? _error : null;
  String? get dashboardError => _tokens != null ? _error : null;

  AppFlow get flow {
    if (!_initialized) return AppFlow.loading;
    if (_onboardingPending) return AppFlow.onboarding;
    if (_editingBaseUrl) return AppFlow.setup;
    if (_baseUrl.isEmpty) return AppFlow.setup;
    if (_tokens == null) return AppFlow.unauthenticated;
    return AppFlow.authenticated;
  }

  Future<void> initialize() async {
    if (_initialized) return;

    final stopwatch = Stopwatch()..start();
    _setBusy(true);
    try {
      final storedBaseUrl = await _storage.readBaseUrl() ?? '';
      _baseUrl = AppConfig.normalizeBaseUrl(storedBaseUrl);
      if (_baseUrl.isEmpty) {
        _baseUrl = AppConfig.normalizeBaseUrl(AppConfig.defaultBaseUrl);
      }
      _localeMode = appLocaleModeFromStorage(await _storage.readLocaleMode());
      _syncLocaleOverride();
      final onboardingSeen = await _storage.readOnboardingSeen() ?? false;
      _onboardingPending = _baseUrl.isEmpty ? true : !onboardingSeen;

      if (_baseUrl.isEmpty) {
        _error = null;
        return;
      }

      _setupClient();
      _tokens = await _storage.readTokens();

      if (_tokens == null) {
        final isReachable = await _probeBaseUrl(_baseUrl);
        if (!isReachable) {
          final defaultUrl = AppConfig.normalizeBaseUrl(
            AppConfig.defaultBaseUrl,
          );

          if (defaultUrl.isNotEmpty && _baseUrl != defaultUrl) {
            final fallbackReachable = await _probeBaseUrl(defaultUrl);
            if (fallbackReachable) {
              _baseUrl = defaultUrl;
              await _storage.saveBaseUrl(_baseUrl);
              _setupClient();
            } else {
              _baseUrl = '';
              await _storage.clearBaseUrl();
              _editingBaseUrl = true;
              _error = localeText(
                ar: 'تعذر الاتصال بالخادم المحفوظ. أدخل رابط خادم صحيح.',
                en: 'Unable to reach the saved server. Enter a valid server URL.',
              );
            }
          } else {
            _baseUrl = '';
            await _storage.clearBaseUrl();
            _editingBaseUrl = true;
            _error = localeText(
              ar: 'تعذر الاتصال بالخادم المحفوظ. أدخل رابط خادم صحيح.',
              en: 'Unable to reach the saved server. Enter a valid server URL.',
            );
          }
        }
      }

      if (_tokens != null) {
        try {
          await _loadSession();
        } on NetworkException {
          // If stored URL differs from default and session fails,
          // attempt fallback to defaultBaseUrl.
          final defaultUrl = AppConfig.normalizeBaseUrl(
            AppConfig.defaultBaseUrl,
          );
          if (defaultUrl.isNotEmpty && _baseUrl != defaultUrl) {
            _baseUrl = defaultUrl;
            await _storage.saveBaseUrl(_baseUrl);
            _setupClient();
            try {
              await _loadSession();
            } on NetworkException {
              // Fallback also failed – show setup screen.
              _baseUrl = '';
              await _storage.clearBaseUrl();
              _editingBaseUrl = true;
            }
          } else {
            // Same URL failed – show setup screen.
            _baseUrl = '';
            await _storage.clearBaseUrl();
            _editingBaseUrl = true;
          }
        }

        // Do not keep a partially-authenticated session.
        if (_tokens != null && _profile == null) {
          await _storage.clearTokens();
          _tokens = null;
        }
      }
    } catch (_) {
      _error = localeText(
        ar: 'تعذر تهيئة التطبيق. تحقق من الإعدادات.',
        en: 'Failed to initialize the app. Please check settings.',
      );
    } finally {
      final remainingSplash = _minimumSplashDuration - stopwatch.elapsed;
      if (remainingSplash > Duration.zero) {
        await Future<void>.delayed(remainingSplash);
      }
      _initialized = true;
      _setBusy(false);
    }
  }

  Future<void> saveBaseUrl(String value) async {
    final normalized = AppConfig.normalizeBaseUrl(value);
    final uri = Uri.tryParse(normalized);

    if (normalized.isEmpty ||
        uri == null ||
        !(uri.hasScheme && uri.host.isNotEmpty)) {
      _error = localeText(
        ar: 'رابط الخادم غير صالح.',
        en: 'Invalid server URL.',
      );
      notifyListeners();
      return;
    }

    _setBusy(true);
    try {
      final probeClient = ApiClient(
        baseUrl: normalized,
        getToken: () => null,
        onUnauthorized: () async {},
      );
      final isReachable = await _probeClientReachable(probeClient);
      if (!isReachable) {
        throw NetworkException(
          localeText(
            ar: 'تعذر الاتصال بالخادم. تحقق من الرابط والاتصال.',
            en: 'Unable to reach server. Check URL and network connection.',
          ),
        );
      }

      _baseUrl = normalized;
      _editingBaseUrl = false;
      await _storage.saveBaseUrl(_baseUrl);
      _setupClient();
      _error = null;
    } on ApiException catch (e) {
      _editingBaseUrl = true;
      _error = e.message;
    } catch (_) {
      _editingBaseUrl = true;
      _error = localeText(
        ar: 'تعذر الاتصال بالخادم. تحقق من الرابط ثم أعد المحاولة.',
        en: 'Unable to connect to server. Check the URL and try again.',
      );
    } finally {
      _setBusy(false);
    }
  }

  void editBaseUrl() {
    _editingBaseUrl = true;
    _error = null;
    notifyListeners();
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (_authApi == null) {
      _error = localeText(
        ar: 'قم بإعداد رابط الخادم أولا.',
        en: 'Please configure the server URL first.',
      );
      notifyListeners();
      return;
    }

    _setBusy(true);
    try {
      _error = null;
      _profile = null;
      _dashboard = null;
      _tracking = null;
      _todayAttendance = null;
      _accountProfile = null;
      _vehiclesOverview = null;

      final sessionTokens = await _authApi!.login(
        username: username,
        password: password,
      );
      _tokens = sessionTokens;
      await _storage.saveTokens(sessionTokens);
      await _loadSession();

      if (_profile == null) {
        throw ApiException(
          _error ??
              localeText(
                ar: 'تم تسجيل الدخول لكن تعذر جلب بيانات المستخدم.',
                en: 'Login succeeded but failed to load user profile.',
              ),
        );
      }
    } on ApiException catch (e) {
      _tokens = null;
      await _storage.clearTokens();
      _error = e.message;
    } catch (_) {
      _tokens = null;
      await _storage.clearTokens();
      _error = localeText(
        ar: 'تعذر تسجيل الدخول حاليا.',
        en: 'Unable to sign in right now.',
      );
    } finally {
      _setBusy(false);
    }
  }

  Future<void> refreshDashboard() async {
    if (_dashboardApi == null) return;
    _setBusy(true);
    try {
      _dashboard = await _dashboardApi!.fetchSummary();

      try {
        _tracking = await _dashboardApi!.fetchTrackingSummary();
      } catch (_) {
        _tracking = null;
      }

      try {
        _todayAttendance = await _attendanceApi?.fetchTodayStatus();
      } catch (_) {
        _todayAttendance = null;
      }

      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _setBusy(false);
    }
  }

  Future<EmployeeTrackingSummary?> loadTrackingSummary({
    bool force = false,
    int hours = 24,
    int limit = 20,
    bool includeHistory = true,
  }) async {
    if (_dashboardApi == null) return null;
    if (!force && _tracking != null) return _tracking;

    try {
      _tracking = await _dashboardApi!.fetchTrackingSummary(
        hours: hours,
        limit: limit,
        includeHistory: includeHistory,
      );
      _error = null;
      notifyListeners();
      return _tracking;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<AttendanceTodayStatus?> loadTodayAttendance({
    bool force = false,
  }) async {
    if (_attendanceApi == null) return null;
    if (!force && _todayAttendance != null) return _todayAttendance;

    try {
      _todayAttendance = await _attendanceApi!.fetchTodayStatus();
      _error = null;
      notifyListeners();
      return _todayAttendance;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<AttendanceDetailsData?> loadAttendanceDetails({
    bool force = false,
    String? month,
  }) async {
    if (_attendanceApi == null) return null;

    final monthKey = month?.trim();
    final cachedMonth = _attendanceDetails?.month;
    if (!force && _attendanceDetails != null && cachedMonth == monthKey) {
      return _attendanceDetails;
    }

    try {
      _attendanceDetails = await _attendanceApi!.fetchAttendanceDetails(
        month: monthKey,
      );
      _error = null;
      notifyListeners();
      return _attendanceDetails;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<String> syncCurrentLocation({
    bool refreshTracking = true,
    String source = 'mobile_tracking',
  }) async {
    if (_attendanceApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة الحضور غير متاحة حالياً.',
          en: 'Attendance service is currently unavailable.',
        ),
      );
    }

    final location = await _locationService.getCurrentLocation();
    final message = await _attendanceApi!.pingLocation(
      latitude: location.latitude,
      longitude: location.longitude,
      accuracy: location.accuracy,
      speedKmh: location.speedKmh,
      source: source,
    );

    if (refreshTracking) {
      await loadTrackingSummary(
        force: true,
        hours: 24,
        limit: 60,
        includeHistory: true,
      );
    }

    return message;
  }

  Future<String> checkInWithCurrentLocation({
    String? faceImagePath,
    double? confidence,
    double? livenessScore,
  }) async {
    if (_attendanceApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة الحضور غير متاحة حالياً.',
          en: 'Attendance service is currently unavailable.',
        ),
      );
    }

    final location = await _locationService.getCurrentLocation();
    try {
      final message = await _attendanceApi!.checkIn(
        latitude: location.latitude,
        longitude: location.longitude,
        accuracy: location.accuracy,
        speedKmh: location.speedKmh,
        faceImagePath: faceImagePath,
        confidence: confidence,
        livenessScore: livenessScore,
      );

      await loadTodayAttendance(force: true);
      await loadTrackingSummary(
        force: true,
        hours: 24,
        limit: 60,
        includeHistory: true,
      );
      return message;
    } finally {
      _cleanupTempFile(faceImagePath);
    }
  }

  Future<String> checkOutWithCurrentLocation({
    String? faceImagePath,
    double? confidence,
    double? livenessScore,
  }) async {
    if (_attendanceApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة الحضور غير متاحة حالياً.',
          en: 'Attendance service is currently unavailable.',
        ),
      );
    }

    final location = await _locationService.getCurrentLocation();
    try {
      final message = await _attendanceApi!.checkOut(
        latitude: location.latitude,
        longitude: location.longitude,
        accuracy: location.accuracy,
        speedKmh: location.speedKmh,
        faceImagePath: faceImagePath,
        confidence: confidence,
        livenessScore: livenessScore,
      );

      await loadTodayAttendance(force: true);
      await loadTrackingSummary(
        force: true,
        hours: 24,
        limit: 60,
        includeHistory: true,
      );
      return message;
    } finally {
      _cleanupTempFile(faceImagePath);
    }
  }

  Future<void> loadAccountProfile({bool force = false}) async {
    if (_accountApi == null) return;
    if (!force && _accountProfile != null) return;

    _setBusy(true);
    try {
      _accountProfile = await _accountApi!.fetchAccountProfile();
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _setBusy(false);
    }
  }

  Future<VehiclesOverview?> loadVehiclesOverview({bool force = false}) async {
    if (_vehiclesApi == null) return null;
    if (!force && _vehiclesOverview != null) return _vehiclesOverview;

    try {
      _vehiclesOverview = await _vehiclesApi!.fetchVehiclesOverview();
      _error = null;
      notifyListeners();
      return _vehiclesOverview;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<String> submitQuickCarWashRequest({
    required String vehicleId,
    required String serviceType,
    List<String> imagePaths = const [],
  }) async {
    if (_vehiclesApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة المركبات غير متاحة حالياً.',
          en: 'Vehicles service is currently unavailable.',
        ),
      );
    }

    return _vehiclesApi!.createCarWashRequest(
      vehicleId: vehicleId,
      serviceType: serviceType,
      imagePaths: imagePaths,
    );
  }

  Future<String> submitQuickMaintenanceRequest({
    required String vehicleId,
    required String description,
  }) async {
    if (_vehiclesApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة المركبات غير متاحة حالياً.',
          en: 'Vehicles service is currently unavailable.',
        ),
      );
    }

    return _vehiclesApi!.createMaintenanceRequest(
      vehicleId: vehicleId,
      description: description,
    );
  }

  Future<String> submitQuickFaultReport({
    required String vehicleId,
    required String description,
  }) async {
    if (_vehiclesApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة المركبات غير متاحة حالياً.',
          en: 'Vehicles service is currently unavailable.',
        ),
      );
    }

    return _vehiclesApi!.createFaultReport(
      vehicleId: vehicleId,
      description: description,
    );
  }

  Future<String> submitQuickAccidentReport({
    required String vehicleId,
    required String driverName,
    required String description,
    String severity = 'متوسط',
    String? location,
  }) async {
    if (_vehiclesApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة المركبات غير متاحة حالياً.',
          en: 'Vehicles service is currently unavailable.',
        ),
      );
    }

    return _vehiclesApi!.submitAccidentReport(
      vehicleId: vehicleId,
      driverName: driverName,
      description: description,
      severity: severity,
      location: location,
    );
  }

  Future<List<EmployeeRequestSummary>> fetchEmployeeRequests({
    String? status,
    String? type,
    bool includeLeave = true,
  }) async {
    if (_requestsApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة الطلبات غير متاحة حالياً.',
          en: 'Requests service is currently unavailable.',
        ),
      );
    }

    return _requestsApi!.fetchEmployeeRequests(
      status: status,
      type: type,
      includeLeave: includeLeave,
    );
  }

  Future<String> submitLeaveRequest({
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    String? reason,
  }) async {
    if (_requestsApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة الطلبات غير متاحة حالياً.',
          en: 'Requests service is currently unavailable.',
        ),
      );
    }

    String toIsoDate(DateTime value) {
      final month = value.month.toString().padLeft(2, '0');
      final day = value.day.toString().padLeft(2, '0');
      return '${value.year}-$month-$day';
    }

    return _requestsApi!.createLeaveRequest(
      leaveType: leaveType,
      startDateIso: toIsoDate(startDate),
      endDateIso: toIsoDate(endDate),
      reason: reason,
    );
  }

  Future<String> submitAdvancePaymentRequest({
    required double amount,
    required String reason,
    int? installments,
  }) async {
    if (_requestsApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة الطلبات غير متاحة حالياً.',
          en: 'Requests service is currently unavailable.',
        ),
      );
    }
    return _requestsApi!.createAdvancePaymentRequest(
      amount: amount,
      reason: reason,
      installments: installments,
    );
  }

  Future<String> submitInvoiceRequest({
    required double amount,
    required String attachmentPath,
    String? vendorName,
    DateTime? invoiceDate,
    String? description,
  }) async {
    if (_requestsApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة الطلبات غير متاحة حالياً.',
          en: 'Requests service is currently unavailable.',
        ),
      );
    }
    String? invoiceDateIso;
    if (invoiceDate != null) {
      final m = invoiceDate.month.toString().padLeft(2, '0');
      final d = invoiceDate.day.toString().padLeft(2, '0');
      invoiceDateIso = '${invoiceDate.year}-$m-$d';
    }
    return _requestsApi!.createInvoiceRequest(
      amount: amount,
      attachmentPath: attachmentPath,
      vendorName: vendorName,
      invoiceDateIso: invoiceDateIso,
      description: description,
    );
  }

  Future<String> submitGeneralRequest({
    required String title,
    required String description,
  }) async {
    if (_requestsApi == null) {
      throw ApiException(
        localeText(
          ar: 'خدمة الطلبات غير متاحة حالياً.',
          en: 'Requests service is currently unavailable.',
        ),
      );
    }
    return _requestsApi!.createGeneralRequest(
      title: title,
      description: description,
    );
  }

  Future<AccountProfile?> updateAccountProfile({
    String? residenceDetails,
    String? residenceLocationUrl,
    DateTime? residenceExpiryDate,
    DateTime? licenseExpiryDate,
    String? personalImagePath,
    String? passportImagePath,
    String? identityImagePath,
    String? licenseImagePath,
    List<String> housingImagePaths = const [],
    List<String> removeHousingImageUrls = const [],
    bool replaceHousingImages = false,
  }) async {
    if (_accountApi == null) return null;

    _setBusy(true);
    try {
      _accountProfile = await _accountApi!.updateAccountProfile(
        residenceDetails: residenceDetails,
        residenceLocationUrl: residenceLocationUrl,
        residenceExpiryDate: residenceExpiryDate,
        licenseExpiryDate: licenseExpiryDate,
        personalImagePath: personalImagePath,
        passportImagePath: passportImagePath,
        identityImagePath: identityImagePath,
        licenseImagePath: licenseImagePath,
        housingImagePaths: housingImagePaths,
        removeHousingImageUrls: removeHousingImageUrls,
        replaceHousingImages: replaceHousingImages,
      );
      _error = null;
      return _accountProfile;
    } on ApiException catch (e) {
      _error = e.message;
      return null;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> logout() async {
    _setBusy(true);
    try {
      _tokens = null;
      _profile = null;
      _dashboard = null;
      _tracking = null;
      _todayAttendance = null;
      _accountProfile = null;
      _vehiclesOverview = null;
      _requestsApi = null;
      _error = null;
      await _storage.clearTokens();
    } finally {
      _setBusy(false);
    }
  }

  Future<void> resetSetup() async {
    _setBusy(true);
    try {
      _baseUrl = '';
      _onboardingPending = true;
      _tokens = null;
      _profile = null;
      _dashboard = null;
      _tracking = null;
      _todayAttendance = null;
      _accountProfile = null;
      _vehiclesOverview = null;
      _error = null;
      _client = null;
      _authApi = null;
      _dashboardApi = null;
      _accountApi = null;
      _vehiclesApi = null;
      _attendanceApi = null;
      await _storage.clearTokens();
      await _storage.clearBaseUrl();
      await _storage.saveOnboardingSeen(false);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> retry() async {
    _error = null;
    notifyListeners();

    if (_tokens != null) {
      await refreshDashboard();
    }
  }

  Future<void> setLocaleMode(AppLocaleMode value) async {
    if (_localeMode == value) return;

    _localeMode = value;
    _syncLocaleOverride();
    await _storage.saveLocaleMode(value.name);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    if (!_onboardingPending) return;

    _onboardingPending = false;
    await _storage.saveOnboardingSeen(true);
    notifyListeners();
  }

  void _setupClient() {
    _client = ApiClient(
      baseUrl: _baseUrl,
      getToken: () => _tokens?.accessToken,
      onUnauthorized: () async {
        await logout();
      },
    );
    _authApi = AuthApi(_client!);
    _dashboardApi = DashboardApi(_client!);
    _accountApi = AccountApi(_client!);
    _vehiclesApi = VehiclesApi(_client!);
    _requestsApi = RequestsApi(_client!);
    _attendanceApi = AttendanceApi(_client!);
  }

  Future<bool> _probeBaseUrl(String baseUrl) async {
    final normalized = AppConfig.normalizeBaseUrl(baseUrl);
    if (normalized.isEmpty) {
      return false;
    }

    final probeClient = ApiClient(
      baseUrl: normalized,
      getToken: () => null,
      onUnauthorized: () async {},
    );

    return _probeClientReachable(probeClient);
  }

  Future<bool> _probeClientReachable(ApiClient probeClient) async {
    const probePaths = <String>[ApiPaths.mobileManifest, '/auth/login', '/'];

    for (final path in probePaths) {
      try {
        await probeClient.get(path);
        return true;
      } on ApiException catch (e) {
        // Any HTTP response from the server confirms the URL is reachable.
        if (e.statusCode != null) {
          return true;
        }
      } catch (_) {
        // Continue trying fallback probe paths.
      }
    }

    return false;
  }

  Future<void> _loadSession() async {
    if (_client == null ||
        _authApi == null ||
        _dashboardApi == null ||
        _accountApi == null ||
        _vehiclesApi == null) {
      return;
    }

    try {
      // Single call to complete-profile — extracts profile, dashboard, and vehicles
      final response = await _client!.post(ApiPaths.mobileDashboard, body: {});

      _profile = _authApi!.parseProfile(response);
      _dashboard = _dashboardApi!.parseSummary(response);
      _vehiclesOverview = VehiclesOverview.fromResponse(response);

      try {
        _tracking = await _dashboardApi!.fetchTrackingSummary();
      } catch (_) {
        _tracking = null;
      }

      try {
        _accountProfile = await _accountApi!.fetchAccountProfile();
      } catch (_) {
        _accountProfile = null;
      }

      try {
        await loadFaceStatus();
      } catch (_) {
        // غير حرجة
      }

      _error = null;
    } on UnauthorizedException {
      await logout();
    } on NetworkException {
      rethrow;
    } on ApiException catch (e) {
      _error = e.message;
    }
  }

  void _setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }

  void _syncLocaleOverride() {
    switch (_localeMode) {
      case AppLocaleMode.arabic:
        setLocaleTextOverride('ar');
      case AppLocaleMode.english:
        setLocaleTextOverride('en');
      case AppLocaleMode.system:
        setLocaleTextOverride(null);
    }
  }

  void _cleanupTempFile(String? path) {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
    } catch (_) {
      // Best-effort cleanup.
    }
  }

  // ── Face Enrollment ──────────────────────────────────────────────────────

  /// جلب حالة تسجيل البصمة للموظف الحالي
  Future<void> loadFaceStatus({bool force = false}) async {
    if (_attendanceApi == null) return;
    if (!force && _faceEnrollmentStatus != null) return;
    try {
      _faceEnrollmentStatus = await _attendanceApi!.fetchFaceStatus();
      notifyListeners();
    } catch (_) {
      // غير حرجة — تُجاهَل
    }
  }

  /// تسجيل بصمة الوجه — يُرسل الصورة فقط للخادم الذي يستخرج الـ embedding
  /// الصورة لا تُخزَّن في الخادم
  Future<FaceEnrollResult> enrollFace({
    required String faceImagePath,
    bool force = false,
  }) async {
    if (_attendanceApi == null) {
      return const FaceEnrollResult(
        success: false,
        enrolled: false,
        message: 'خدمة الحضور غير متاحة حالياً.',
      );
    }
    final result = await _attendanceApi!.enrollFace(
      faceImagePath: faceImagePath,
      force: force,
    );
    if (result.success) {
      _faceEnrollmentStatus = FaceEnrollmentStatus(
        isEnrolled: true,
        enrolledAt: result.enrolledAt,
      );
      notifyListeners();
    }
    return result;
  }
}
