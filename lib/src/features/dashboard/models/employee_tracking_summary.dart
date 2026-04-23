class EmployeeTrackingSummary {
  const EmployeeTrackingSummary({
    required this.hasLocation,
    required this.connectionStatus,
    required this.statusText,
    required this.historyCount,
    this.recordedAt,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.speedKmh,
    this.ageMinutes,
    this.geofenceName,
    this.geofenceInside,
    this.geofenceDistanceMeters,
    this.geofenceRadiusMeters,
    this.geofenceCenterLatitude,
    this.geofenceCenterLongitude,
    this.vehicleName,
    this.departmentName,
    this.history = const <EmployeeTrackingPoint>[],
  });

  final bool hasLocation;
  final String connectionStatus;
  final String statusText;
  final int historyCount;
  final DateTime? recordedAt;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final double? speedKmh;
  final double? ageMinutes;
  final String? geofenceName;
  final bool? geofenceInside;
  final double? geofenceDistanceMeters;
  final double? geofenceRadiusMeters;
  final double? geofenceCenterLatitude;
  final double? geofenceCenterLongitude;
  final String? vehicleName;
  final String? departmentName;
  final List<EmployeeTrackingPoint> history;

  factory EmployeeTrackingSummary.fromJson(
    Map<String, dynamic> json, {
    Map<String, dynamic> employee = const <String, dynamic>{},
    int historyCount = 0,
    List<Map<String, dynamic>> history = const <Map<String, dynamic>>[],
  }) {
    final status = json['status'] is Map<String, dynamic>
        ? json['status'] as Map<String, dynamic>
        : <String, dynamic>{};

    final latestLocation = json['latest_location'] is Map<String, dynamic>
        ? json['latest_location'] as Map<String, dynamic>
        : <String, dynamic>{};

    final geofence = json['geofence'] is Map<String, dynamic>
        ? json['geofence'] as Map<String, dynamic>
        : <String, dynamic>{};

    final vehicle = json['vehicle'] is Map<String, dynamic>
        ? json['vehicle'] as Map<String, dynamic>
        : <String, dynamic>{};

    final plateNumber = (vehicle['plate_number'] ?? '').toString().trim();
    final make = (vehicle['make'] ?? '').toString().trim();
    final model = (vehicle['model'] ?? '').toString().trim();

    final fallbackVehicleName = [
      make,
      model,
    ].where((part) => part.isNotEmpty).join(' ').trim();

    return EmployeeTrackingSummary(
      hasLocation: _parseBool(json['has_location']),
      connectionStatus: (status['connection_status'] ?? 'no_data')
          .toString()
          .trim(),
      statusText: (status['status_text'] ?? '').toString().trim(),
      historyCount: historyCount,
      recordedAt: _parseDateTime(latestLocation['recorded_at']),
      latitude: _parseDouble(latestLocation['latitude']),
      longitude: _parseDouble(latestLocation['longitude']),
      accuracyMeters: _parseDouble(latestLocation['accuracy_meters']),
      speedKmh: _parseDouble(latestLocation['speed_kmh']),
      ageMinutes: _parseDouble(status['age_minutes']),
      geofenceName: (geofence['name'] ?? '').toString().trim().isEmpty
          ? null
          : geofence['name'].toString().trim(),
      geofenceInside: geofence['inside'] is bool
          ? geofence['inside'] as bool
          : null,
      geofenceDistanceMeters: _parseDouble(geofence['distance_meters']),
      geofenceRadiusMeters: _parseDouble(geofence['radius_meters']),
      geofenceCenterLatitude: _parseDouble(geofence['center_latitude']),
      geofenceCenterLongitude: _parseDouble(geofence['center_longitude']),
      vehicleName: plateNumber.isNotEmpty
          ? plateNumber
          : (fallbackVehicleName.isNotEmpty ? fallbackVehicleName : null),
      departmentName: (employee['department'] ?? '').toString().trim().isEmpty
          ? null
          : employee['department'].toString().trim(),
      history: history
          .map(EmployeeTrackingPoint.fromJson)
          .toList(growable: false),
    );
  }

  static bool _parseBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }

  static double? _parseDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}

class EmployeeTrackingPoint {
  const EmployeeTrackingPoint({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
    this.speedKmh,
    this.recordedAt,
    this.source,
  });

  final int id;
  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final double? speedKmh;
  final DateTime? recordedAt;
  final String? source;

  factory EmployeeTrackingPoint.fromJson(Map<String, dynamic> json) {
    final idRaw = json['id'];
    final id = idRaw is int ? idRaw : int.tryParse('$idRaw') ?? 0;

    double parseCoordinate(Object? value) {
      if (value is num) return value.toDouble();
      return double.tryParse('$value') ?? 0;
    }

    return EmployeeTrackingPoint(
      id: id,
      latitude: parseCoordinate(json['latitude']),
      longitude: parseCoordinate(json['longitude']),
      accuracyMeters: EmployeeTrackingSummary._parseDouble(
        json['accuracy_meters'],
      ),
      speedKmh: EmployeeTrackingSummary._parseDouble(json['speed_kmh']),
      recordedAt: EmployeeTrackingSummary._parseDateTime(json['recorded_at']),
      source: (json['source'] ?? '').toString().trim().isEmpty
          ? null
          : json['source'].toString().trim(),
    );
  }
}
