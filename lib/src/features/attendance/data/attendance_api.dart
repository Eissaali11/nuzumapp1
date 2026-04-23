import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/constants/api_paths.dart';
import '../../../core/network/api_client.dart';
import '../models/attendance_details_data.dart';
import '../models/attendance_today_status.dart';

class AttendanceApi {
  AttendanceApi(this._client);

  final ApiClient _client;

  Future<AttendanceTodayStatus> fetchTodayStatus() async {
    final response = await _client.get(ApiPaths.mobileAttendanceToday);
    final data = response['data'];

    if (data is Map<String, dynamic>) {
      return AttendanceTodayStatus.fromJson(data);
    }

    return const AttendanceTodayStatus(
      hasCheckedIn: false,
      hasCheckedOut: false,
    );
  }

  Future<String> checkIn({
    required double latitude,
    required double longitude,
    required double accuracy,
    double? speedKmh,
    String? faceImagePath,
    double? confidence,
    double? livenessScore,
  }) async {
    final map = <String, dynamic>{
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'accuracy': accuracy.toStringAsFixed(2),
      if (speedKmh != null) 'speed_kmh': speedKmh.toStringAsFixed(2),
      if (confidence != null) 'confidence': confidence.toStringAsFixed(4),
      if (livenessScore != null)
        'liveness_score': livenessScore.toStringAsFixed(4),
    };

    if (faceImagePath != null) {
      final bytes = await File(faceImagePath).readAsBytes();
      map['face_image'] = MultipartFile.fromBytes(
        bytes,
        filename: 'face_checkin.jpg',
      );
    }

    final response = await _client.post(
      ApiPaths.mobileAttendanceCheckIn,
      body: FormData.fromMap(map),
    );

    return _extractMessage(response, fallback: 'تم تسجيل الحضور بنجاح');
  }

  Future<String> checkOut({
    required double latitude,
    required double longitude,
    required double accuracy,
    double? speedKmh,
    String? faceImagePath,
    double? confidence,
    double? livenessScore,
  }) async {
    final map = <String, dynamic>{
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'accuracy': accuracy.toStringAsFixed(2),
      if (speedKmh != null) 'speed_kmh': speedKmh.toStringAsFixed(2),
      if (confidence != null) 'confidence': confidence.toStringAsFixed(4),
      if (livenessScore != null)
        'liveness_score': livenessScore.toStringAsFixed(4),
    };

    if (faceImagePath != null) {
      final bytes = await File(faceImagePath).readAsBytes();
      map['face_image'] = MultipartFile.fromBytes(
        bytes,
        filename: 'face_checkout.jpg',
      );
    }

    final response = await _client.post(
      ApiPaths.mobileAttendanceCheckOut,
      body: FormData.fromMap(map),
    );

    return _extractMessage(response, fallback: 'تم تسجيل الانصراف بنجاح');
  }

  Future<String> pingLocation({
    required double latitude,
    required double longitude,
    required double accuracy,
    double? speedKmh,
    String source = 'mobile_tracking',
  }) async {
    final response = await _client.post(
      ApiPaths.mobileAttendanceLocationPing,
      body: FormData.fromMap({
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'accuracy': accuracy.toStringAsFixed(2),
        if (speedKmh != null) 'speed_kmh': speedKmh.toStringAsFixed(2),
        'source': source,
      }),
    );

    return _extractMessage(response, fallback: 'تم تحديث الموقع بنجاح');
  }

  String _extractMessage(
    Map<String, dynamic> response, {
    required String fallback,
  }) {
    final message = response['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }
    return fallback;
  }

  /// التحقق من حالة تسجيل بصمة الوجه للموظف الحالي
  Future<FaceEnrollmentStatus> fetchFaceStatus() async {
    final response = await _client.get(ApiPaths.mobileFaceStatus);
    return FaceEnrollmentStatus.fromJson(response);
  }

  /// تسجيل بصمة الوجه (enrollment) — يُرسل الصورة للسيرفر ليستخرج الـ embedding
  /// الصورة لا تُحفظ في الخادم — يُخزن فقط الـ embedding الرياضي
  Future<FaceEnrollResult> enrollFace({
    required String faceImagePath,
    bool force = false,
  }) async {
    final file = File(faceImagePath.trim());
    final bytes = await file.readAsBytes();
    final filename = faceImagePath.split('/').last.isNotEmpty
        ? faceImagePath.split('/').last
        : 'face_enroll.jpg';

    final formData = FormData();
    formData.fields.add(MapEntry('force', force ? '1' : '0'));
    formData.files.add(
      MapEntry(
        'face_image',
        MultipartFile.fromBytes(bytes, filename: filename),
      ),
    );

    final response = await _client.post(
      ApiPaths.mobileFaceEnroll,
      body: formData,
    );
    return FaceEnrollResult.fromJson(response);
  }

  /// جلب تفاصيل حضور شهر محدد (أو آخر 30 يوم افتراضياً)
  Future<AttendanceDetailsData> fetchAttendanceDetails({String? month}) async {
    final response = await _client.post(
      ApiPaths.mobileDashboard,
      body: {if (month != null && month.trim().isNotEmpty) 'month': month},
    );

    final data = response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : <String, dynamic>{};

    final stats = data['statistics'] is Map<String, dynamic>
        ? data['statistics'] as Map<String, dynamic>
        : <String, dynamic>{};

    final attendanceStats = stats['attendance'] is Map<String, dynamic>
        ? stats['attendance'] as Map<String, dynamic>
        : <String, dynamic>{};

    final attendanceRaw = data['attendance'] is List
        ? (data['attendance'] as List).whereType<Map<String, dynamic>>().toList(
            growable: false,
          )
        : const <Map<String, dynamic>>[];

    int parseInt(Object? value) {
      if (value is int) return value;
      return int.tryParse('$value') ?? 0;
    }

    double parseDouble(Object? value) {
      if (value is num) return value.toDouble();
      return double.tryParse('$value') ?? 0;
    }

    DateTime parseDate(String? value) {
      if (value == null || value.trim().isEmpty) {
        return DateTime.now();
      }
      return DateTime.tryParse(value) ?? DateTime.now();
    }

    final records =
        attendanceRaw
            .map(
              (item) => AttendanceRecordEntry(
                date: parseDate(item['date']?.toString()),
                status: (item['status'] ?? '').toString(),
                checkIn: item['check_in']?.toString(),
                checkOut: item['check_out']?.toString(),
                hoursWorked: parseDouble(item['hours_worked']),
                lateMinutes: parseInt(item['late_minutes']),
                earlyLeaveMinutes: parseInt(item['early_leave_minutes']),
                notes: item['notes']?.toString(),
              ),
            )
            .toList(growable: false)
          ..sort((a, b) => b.date.compareTo(a.date));

    final presentComputed = records.where((e) => e.isPresent).length;
    final absentComputed = records.where((e) => e.isAbsent).length;
    final leaveComputed = records.where((e) => e.isLeave).length;
    final lateComputed = records.where((e) => e.isLate).length;

    final monthLabel = month?.trim().isNotEmpty == true
        ? month!.trim()
        : DateTime.now().toIso8601String().substring(0, 7);

    return AttendanceDetailsData(
      month: monthLabel,
      totalWorkingDays: parseInt(attendanceStats['total_days']) > 0
          ? parseInt(attendanceStats['total_days'])
          : records.length,
      presentDays: parseInt(attendanceStats['present_days']) > 0
          ? parseInt(attendanceStats['present_days'])
          : presentComputed,
      absentDays: absentComputed,
      leaveDays: leaveComputed,
      lateDays: lateComputed,
      records: records,
    );
  }
}

// ── نماذج البصمة ──────────────────────────────────────────────────────────────

class FaceEnrollmentStatus {
  const FaceEnrollmentStatus({required this.isEnrolled, this.enrolledAt});

  final bool isEnrolled;
  final String? enrolledAt;

  factory FaceEnrollmentStatus.fromJson(Map<String, dynamic> json) {
    return FaceEnrollmentStatus(
      isEnrolled: json['is_enrolled'] == true,
      enrolledAt: json['enrolled_at'] as String?,
    );
  }
}

class FaceEnrollResult {
  const FaceEnrollResult({
    required this.success,
    required this.enrolled,
    required this.message,
    this.alreadyRegistered = false,
    this.enrolledAt,
  });

  final bool success;
  final bool enrolled;
  final String message;
  final bool alreadyRegistered;
  final String? enrolledAt;

  factory FaceEnrollResult.fromJson(Map<String, dynamic> json) {
    return FaceEnrollResult(
      success: json['success'] == true,
      enrolled: json['enrolled'] == true,
      message: (json['message'] as String?) ?? '',
      alreadyRegistered: json['already_registered'] == true,
      enrolledAt: json['enrolled_at'] as String?,
    );
  }
}
