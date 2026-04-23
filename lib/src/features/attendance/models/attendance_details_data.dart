class AttendanceDetailsData {
  const AttendanceDetailsData({
    required this.month,
    required this.totalWorkingDays,
    required this.presentDays,
    required this.absentDays,
    required this.leaveDays,
    required this.lateDays,
    required this.records,
  });

  final String month;
  final int totalWorkingDays;
  final int presentDays;
  final int absentDays;
  final int leaveDays;
  final int lateDays;
  final List<AttendanceRecordEntry> records;
}

class AttendanceRecordEntry {
  const AttendanceRecordEntry({
    required this.date,
    required this.status,
    this.checkIn,
    this.checkOut,
    this.hoursWorked = 0,
    this.lateMinutes = 0,
    this.earlyLeaveMinutes = 0,
    this.notes,
  });

  final DateTime date;
  final String status;
  final String? checkIn;
  final String? checkOut;
  final double hoursWorked;
  final int lateMinutes;
  final int earlyLeaveMinutes;
  final String? notes;

  bool get isPresent {
    final normalized = status.trim();
    return normalized.contains('حاضر') ||
        normalized.toLowerCase().contains('present');
  }

  bool get isAbsent {
    final normalized = status.trim();
    return normalized.contains('غائب') ||
        normalized.contains('غياب') ||
        normalized.toLowerCase().contains('absent');
  }

  bool get isLeave {
    final normalized = status.trim();
    return normalized.contains('إجازة') ||
        normalized.contains('اجازة') ||
        normalized.toLowerCase().contains('leave') ||
        normalized.contains('عطلة');
  }

  bool get isLate {
    final normalized = status.trim();
    return lateMinutes > 0 ||
        normalized.contains('تأخير') ||
        normalized.contains('متأخر') ||
        normalized.toLowerCase().contains('late');
  }
}
