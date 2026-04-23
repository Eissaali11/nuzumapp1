class DashboardSummary {
  const DashboardSummary({
    required this.totalEmployees,
    required this.totalVehicles,
    required this.attendanceToday,
    required this.pendingOperations,
  });

  final int totalEmployees;
  final int totalVehicles;
  final int attendanceToday;
  final int pendingOperations;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value is int) return value;
      return int.tryParse('$value') ?? 0;
    }

    return DashboardSummary(
      totalEmployees: parseInt(
        json['total_employees'] ?? json['employees_total'],
      ),
      totalVehicles: parseInt(json['total_vehicles'] ?? json['vehicles_total']),
      attendanceToday: parseInt(
        json['attendance_today'] ?? json['today_attendance'],
      ),
      pendingOperations: parseInt(
        json['pending_operations'] ?? json['operations_pending'],
      ),
    );
  }
}
