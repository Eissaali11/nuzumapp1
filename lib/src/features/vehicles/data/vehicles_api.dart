import 'package:dio/dio.dart';

import '../../../core/constants/api_paths.dart';
import '../../../core/network/api_client.dart';
import '../models/vehicles_overview.dart';

class VehiclesApi {
  VehiclesApi(this._client);

  final ApiClient _client;

  Future<VehiclesOverview> fetchVehiclesOverview() async {
    final response = await _client.post(ApiPaths.mobileDashboard, body: {});
    return VehiclesOverview.fromResponse(response);
  }

  Future<String> createCarWashRequest({
    required String vehicleId,
    required String serviceType,
    List<String> imagePaths = const [],
  }) async {
    const mediaFields = [
      'photo_plate',
      'photo_front',
      'photo_back',
      'photo_right_side',
      'photo_left_side',
    ];

    final formData = FormData();
    formData.fields.add(
      MapEntry('vehicle_id', _normalizeVehicleId(vehicleId).toString()),
    );
    formData.fields.add(MapEntry('service_type', serviceType));

    final uploadCount = imagePaths.length < mediaFields.length
        ? imagePaths.length
        : mediaFields.length;
    for (var index = 0; index < uploadCount; index++) {
      final imagePath = imagePaths[index].trim();
      if (imagePath.isEmpty) continue;

      final normalized = imagePath.replaceAll('\\', '/');
      final parts = normalized.split('/');
      final filename = parts.isEmpty ? 'upload.jpg' : parts.last;

      formData.files.add(
        MapEntry(
          mediaFields[index],
          await MultipartFile.fromFile(imagePath, filename: filename),
        ),
      );
    }

    final response = await _client.post(
      ApiPaths.mobileCreateCarWashRequest,
      body: formData,
    );
    return _extractMessage(response, fallback: 'تم إرسال طلب الغسيل بنجاح');
  }

  Future<String> createMaintenanceRequest({
    required String vehicleId,
    required String description,
  }) async {
    final normalizedDescription = description.trim();
    final response = await _client.post(
      ApiPaths.mobileEmployeeRequests,
      body: {
        'type': 'CAR_INSPECTION',
        'title': 'طلب صيانة مركبة',
        'description': normalizedDescription,
        'details': {
          'vehicle_id': _normalizeVehicleId(vehicleId),
          'inspection_type': 'maintenance',
        },
      },
    );

    return _extractMessage(response, fallback: 'تم إرسال طلب الصيانة بنجاح');
  }

  Future<String> createFaultReport({
    required String vehicleId,
    required String description,
  }) async {
    final normalizedDescription = description.trim();
    final response = await _client.post(
      ApiPaths.mobileEmployeeRequests,
      body: {
        'type': 'CAR_INSPECTION',
        'title': 'بلاغ عطل مركبة',
        'description': normalizedDescription,
        'details': {
          'vehicle_id': _normalizeVehicleId(vehicleId),
          'inspection_type': 'fault',
        },
      },
    );

    return _extractMessage(response, fallback: 'تم إرسال بلاغ العطل بنجاح');
  }

  Future<String> submitAccidentReport({
    required String vehicleId,
    required String driverName,
    required String description,
    String severity = 'متوسط',
    String? location,
  }) async {
    final formData = FormData.fromMap({
      'vehicle_id': _normalizeVehicleId(vehicleId),
      'accident_date': _formatDate(DateTime.now()),
      'driver_name': driverName.trim(),
      'description': description.trim(),
      'severity': severity,
      if (location != null && location.trim().isNotEmpty)
        'location': location.trim(),
    });

    final response = await _client.post(
      ApiPaths.mobileAccidentReportSubmit,
      body: formData,
    );
    return _extractMessage(response, fallback: 'تم إرسال بلاغ الحادث بنجاح');
  }

  Object _normalizeVehicleId(String rawVehicleId) {
    final cleaned = rawVehicleId.trim();
    final asInt = int.tryParse(cleaned);
    if (asInt != null) return asInt;
    return cleaned;
  }

  String _extractMessage(
    Map<String, dynamic> response, {
    required String fallback,
  }) {
    final message = response['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message.trim();
    }
    return fallback;
  }

  String _formatDate(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}
