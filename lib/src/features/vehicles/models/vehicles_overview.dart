import '../../../core/config/app_config.dart';

class VehiclesOverview {
  const VehiclesOverview({
    required this.currentVehicle,
    required this.assignedVehicles,
    required this.operations,
    required this.totalCars,
    required this.activeCars,
    required this.maintenanceCars,
    required this.retiredCars,
  });

  final AssignedVehicle? currentVehicle;
  final List<AssignedVehicle> assignedVehicles;
  final List<VehicleOperation> operations;
  final int totalCars;
  final int activeCars;
  final int maintenanceCars;
  final int retiredCars;

  factory VehiclesOverview.fromResponse(Map<String, dynamic> response) {
    final payload = response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : response;

    final currentRaw = payload['current_car'];
    final previousRaw = payload['previous_cars'];
    final operationsRaw = payload['operations'];
    final statsRaw = payload['statistics'];

    final currentVehicle = currentRaw is Map<String, dynamic>
        ? AssignedVehicle.fromJson(currentRaw, isCurrent: true)
        : null;

    final previousVehicles = previousRaw is List
        ? previousRaw
              .whereType<Map<String, dynamic>>()
              .map((item) => AssignedVehicle.fromJson(item, isCurrent: false))
              .toList(growable: false)
        : const <AssignedVehicle>[];

    final assignedVehicles = <AssignedVehicle>[
      // ignore: use_null_aware_elements
      if (currentVehicle case final current?) current,
      ...previousVehicles,
    ];

    final operations = operationsRaw is List
        ? operationsRaw
              .whereType<Map<String, dynamic>>()
              .map(VehicleOperation.fromJson)
              .toList(growable: false)
        : const <VehicleOperation>[];

    final stats = statsRaw is Map<String, dynamic>
        ? statsRaw['cars'] is Map<String, dynamic>
              ? statsRaw['cars'] as Map<String, dynamic>
              : <String, dynamic>{}
        : <String, dynamic>{};

    return VehiclesOverview(
      currentVehicle: currentVehicle,
      assignedVehicles: assignedVehicles,
      operations: operations,
      totalCars: _parseInt(stats['total_cars']),
      activeCars: _parseInt(stats['active_cars']),
      maintenanceCars: _parseInt(stats['maintenance_cars']),
      retiredCars: _parseInt(stats['retired_cars']),
    );
  }

  List<VehicleOperation> operationsForVehicle(String vehicleId) {
    final targetId = vehicleId.trim();
    final targetNumeric = int.tryParse(targetId);

    return operations
        .where((item) {
          final carId = item.carId.trim();
          if (carId == targetId) return true;

          final carNumeric = int.tryParse(carId);
          if (targetNumeric != null && carNumeric != null) {
            return targetNumeric == carNumeric;
          }
          return false;
        })
        .toList(growable: false);
  }

  static int _parseInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('${value ?? ''}') ?? 0;
  }
}

class AssignedVehicle {
  const AssignedVehicle({
    required this.id,
    required this.plateNumber,
    required this.model,
    required this.color,
    required this.status,
    required this.assignedDate,
    required this.unassignedDate,
    required this.notes,
    required this.photo,
    required this.isCurrent,
  });

  final String id;
  final String plateNumber;
  final String model;
  final String color;
  final String status;
  final DateTime? assignedDate;
  final DateTime? unassignedDate;
  final String? notes;
  final String? photo;
  final bool isCurrent;

  factory AssignedVehicle.fromJson(
    Map<String, dynamic> json, {
    required bool isCurrent,
  }) {
    return AssignedVehicle(
      id: (json['car_id'] ?? '').toString().trim(),
      plateNumber: (json['plate_number'] ?? '').toString().trim(),
      model: (json['model'] ?? '').toString().trim(),
      color: (json['color'] ?? '').toString().trim(),
      status: (json['status'] ?? '').toString().trim(),
      assignedDate: _parseDate(json['assigned_date']),
      unassignedDate: _parseDate(json['unassigned_date']),
      notes: _toNullableText(json['notes']),
      photo: _toNullableText(json['photo']),
      isCurrent: isCurrent,
    );
  }

  String get displayName {
    if (model.isNotEmpty) return model;
    if (plateNumber.isNotEmpty) return plateNumber;
    return 'مركبة غير معرفة';
  }

  String get plateDisplay {
    if (plateNumber.isNotEmpty) return plateNumber;
    return '-';
  }

  static DateTime? _parseDate(Object? value) {
    final text = (value ?? '').toString().trim();
    if (text.isEmpty) return null;
    return DateTime.tryParse(text);
  }

  static String? _toNullableText(Object? value) {
    final text = (value ?? '').toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'none' || text == 'null') {
      return null;
    }
    return text;
  }
}

class VehicleOperation {
  const VehicleOperation({
    required this.id,
    required this.type,
    required this.date,
    required this.carId,
    required this.carPlateNumber,
    required this.clientName,
    required this.clientPhone,
    required this.address,
    required this.status,
    required this.notes,
    this.pdfUrl,
  });

  final String id;
  final String type;
  final DateTime? date;
  final String carId;
  final String? carPlateNumber;
  final String? clientName;
  final String? clientPhone;
  final String? address;
  final String status;
  final String? notes;
  final String? pdfUrl;

  factory VehicleOperation.fromJson(Map<String, dynamic> json) {
    return VehicleOperation(
      id: (json['operation_id'] ?? '').toString().trim(),
      type: (json['type'] ?? '').toString().trim(),
      date: _parseDateTime(json['date']),
      carId: (json['car_id'] ?? '').toString().trim(),
      carPlateNumber: _toNullableText(json['car_plate_number']),
      clientName: _toNullableText(json['client_name']),
      clientPhone: _toNullableText(json['client_phone']),
      address: _toNullableText(json['address']),
      status: (json['status'] ?? '').toString().trim(),
      notes: _toNullableText(json['notes']),
      pdfUrl: _buildPdfUrl(
        handoverId: json['handover_id'],
        pdfUrl: json['pdf_url'],
        operationId: json['operation_id'],
      ),
    );
  }

  static String? _buildPdfUrl({
    required Object? handoverId,
    required Object? pdfUrl,
    required Object? operationId,
  }) {
    final resolvedHandoverId = _parseHandoverId(handoverId, operationId);
    if (resolvedHandoverId != null) {
      return _buildPdfFromId(resolvedHandoverId);
    }

    final text = (pdfUrl ?? '').toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'none' || text == 'null') {
      return null;
    }

    final configuredBase = AppConfig.defaultBaseUrl.trim();
    if (configuredBase.isNotEmpty) {
      try {
        final uri = Uri.parse(text);
        final base = Uri.parse(configuredBase);
        final normalized = uri.replace(
          scheme: base.scheme,
          host: base.host,
          port: base.hasPort ? base.port : null,
        );
        return normalized.toString();
      } catch (_) {
        return text;
      }
    }

    return text;
  }

  static int? _parseHandoverId(Object? handoverId, Object? operationId) {
    if (handoverId is int) return handoverId;

    final handoverText = (handoverId ?? '').toString().trim();
    if (handoverText.isNotEmpty) {
      final parsed = int.tryParse(handoverText);
      if (parsed != null) return parsed;
    }

    final opText = (operationId ?? '').toString().trim();
    if (opText.toUpperCase().startsWith('OP-')) {
      return int.tryParse(opText.substring(3));
    }

    return null;
  }

  static String _buildPdfFromId(int handoverId) {
    final base = AppConfig.defaultBaseUrl.isNotEmpty
        ? AppConfig.defaultBaseUrl
        : 'http://127.0.0.1:5000';
    return '$base/vehicles/handover/$handoverId/pdf/public';
  }

  static DateTime? _parseDateTime(Object? value) {
    final text = (value ?? '').toString().trim();
    if (text.isEmpty) return null;
    return DateTime.tryParse(text);
  }

  static String? _toNullableText(Object? value) {
    final text = (value ?? '').toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'none' || text == 'null') {
      return null;
    }
    return text;
  }
}
