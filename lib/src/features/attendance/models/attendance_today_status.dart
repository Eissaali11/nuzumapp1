class AttendanceTodayStatus {
  const AttendanceTodayStatus({
    required this.hasCheckedIn,
    required this.hasCheckedOut,
    this.checkIn,
    this.checkOut,
    this.date,
  });

  final bool hasCheckedIn;
  final bool hasCheckedOut;
  final String? checkIn;
  final String? checkOut;
  final String? date;

  factory AttendanceTodayStatus.fromJson(Map<String, dynamic> json) {
    bool parseBool(Object? value) {
      if (value is bool) return value;
      final normalized = (value ?? '').toString().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }

    return AttendanceTodayStatus(
      hasCheckedIn: parseBool(json['has_checked_in']),
      hasCheckedOut: parseBool(json['has_checked_out']),
      checkIn: json['check_in']?.toString(),
      checkOut: json['check_out']?.toString(),
      date: json['date']?.toString(),
    );
  }
}
