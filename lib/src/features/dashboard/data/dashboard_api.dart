import '../../../core/constants/api_paths.dart';
import '../../../core/network/api_client.dart';
import '../models/dashboard_summary.dart';
import '../models/employee_tracking_summary.dart';

class DashboardApi {
  DashboardApi(this._client);

  final ApiClient _client;

  Future<DashboardSummary> fetchSummary() async {
    final response = await _client.post(ApiPaths.mobileDashboard, body: {});
    return parseSummary(response);
  }

  DashboardSummary parseSummary(Map<String, dynamic> response) {
    final data = response['data'];

    int parseInt(Object? value) {
      if (value is int) return value;
      return int.tryParse('$value') ?? 0;
    }

    if (data is Map<String, dynamic>) {
      final statsRaw = data['statistics'];
      final attendanceRaw = statsRaw is Map<String, dynamic>
          ? statsRaw['attendance']
          : null;
      final carsRaw = statsRaw is Map<String, dynamic>
          ? statsRaw['cars']
          : null;
      final operationsRaw = statsRaw is Map<String, dynamic>
          ? statsRaw['operations']
          : null;

      final attendance = attendanceRaw is Map<String, dynamic>
          ? attendanceRaw
          : <String, dynamic>{};
      final cars = carsRaw is Map<String, dynamic>
          ? carsRaw
          : <String, dynamic>{};
      final operations = operationsRaw is Map<String, dynamic>
          ? operationsRaw
          : <String, dynamic>{};

      return DashboardSummary(
        totalEmployees: 1,
        totalVehicles: parseInt(cars['total_cars']),
        attendanceToday: parseInt(
          attendance['present_days'] ?? attendance['total_days'],
        ),
        pendingOperations: parseInt(
          operations['total_operations'] ?? operations['completed_count'],
        ),
      );
    }

    return DashboardSummary.fromJson(response);
  }

  Future<EmployeeTrackingSummary?> fetchTrackingSummary({
    int hours = 24,
    int limit = 20,
    bool includeHistory = true,
  }) async {
    final normalizedHours = hours.clamp(1, 168);
    final normalizedLimit = limit.clamp(1, 100);

    final response = await _client.get(
      ApiPaths.mobileEmployeeTracking,
      query: {
        'hours': normalizedHours,
        'limit': normalizedLimit,
        'include_history': includeHistory,
      },
    );
    final data = response['data'];

    if (data is! Map<String, dynamic>) {
      return null;
    }

    final tracking = data['tracking'];
    if (tracking is! Map<String, dynamic>) {
      return null;
    }

    final employee = data['employee'] is Map<String, dynamic>
        ? data['employee'] as Map<String, dynamic>
        : <String, dynamic>{};

    int parseInt(Object? value) {
      if (value is int) return value;
      return int.tryParse('$value') ?? 0;
    }

    final historyMeta = data['history_meta'] is Map<String, dynamic>
        ? data['history_meta'] as Map<String, dynamic>
        : <String, dynamic>{};

    final historyRaw = data['history'] is List
        ? (data['history'] as List).whereType<Map<String, dynamic>>().toList(
            growable: false,
          )
        : const <Map<String, dynamic>>[];

    return EmployeeTrackingSummary.fromJson(
      tracking,
      employee: employee,
      historyCount: parseInt(historyMeta['count']),
      history: historyRaw,
    );
  }
}
