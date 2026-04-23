import 'package:dio/dio.dart';

import '../../../core/constants/api_paths.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_exceptions.dart';
import '../models/employee_request_summary.dart';

class RequestsApi {
  RequestsApi(this._client);

  final ApiClient _client;

  Future<List<EmployeeRequestSummary>> fetchEmployeeRequests({
    String? status,
    String? type,
    bool includeLeave = true,
  }) async {
    final query = <String, dynamic>{
      'page': 1,
      'per_page': 100,
      'include_leave': includeLeave ? 1 : 0,
    };

    final statusText = (status ?? '').trim();
    if (statusText.isNotEmpty) {
      query['status'] = statusText;
    }

    final typeText = (type ?? '').trim();
    if (typeText.isNotEmpty) {
      query['type'] = typeText;
    }

    final response = await _client.get(
      ApiPaths.mobileEmployeeRequests,
      query: query,
    );
    final items = response['requests'];
    if (items is! List) {
      return const [];
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map(EmployeeRequestSummary.fromJson)
        .toList(growable: false);
  }

  Future<String> createLeaveRequest({
    required String leaveType,
    required String startDateIso,
    required String endDateIso,
    String? reason,
  }) async {
    final response = await _client.post(
      ApiPaths.mobileEmployeeRequests,
      body: {
        'type': 'LEAVE',
        'title': 'طلب إجازة',
        'description': (reason ?? '').trim(),
        'details': {
          'leave_type': leaveType,
          'start_date': startDateIso,
          'end_date': endDateIso,
          'reason': (reason ?? '').trim(),
        },
      },
    );

    final message = response['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message.trim();
    }

    return 'تم إرسال طلب الإجازة بنجاح';
  }

  Future<String> createAdvancePaymentRequest({
    required double amount,
    required String reason,
    int? installments,
  }) async {
    final response = await _client.post(
      ApiPaths.mobileEmployeeRequests,
      body: {
        'type': 'ADVANCE_PAYMENT',
        'title': 'طلب سلفة مالية',
        'amount': amount,
        'description': reason,
        'details': {
          'requested_amount': amount,
          'reason': reason,
          ...?(installments == null ? null : {'installments': installments}),
        },
      },
    );
    final message = response['message'];
    if (message is String && message.trim().isNotEmpty) return message.trim();
    return 'تم إرسال طلب السلفة بنجاح';
  }

  Future<String> createInvoiceRequest({
    required double amount,
    required String attachmentPath,
    String? vendorName,
    String? invoiceDateIso,
    String? description,
  }) async {
    final response = await _client.post(
      ApiPaths.mobileEmployeeRequests,
      body: {
        'type': 'INVOICE',
        'title': 'طلب فاتورة مشتريات',
        'amount': amount,
        'description': description ?? '',
        'details': {
          'vendor_name': vendorName ?? '',
          ...?(invoiceDateIso == null
              ? null
              : {'invoice_date': invoiceDateIso}),
        },
      },
    );

    final requestId = _extractRequestId(response);
    if (requestId == null) {
      throw ApiException('تعذر إنشاء طلب الفاتورة: معرف الطلب غير متوفر');
    }

    final filename = _filenameFromPath(attachmentPath);
    final formData = FormData();
    formData.files.add(
      MapEntry(
        'files',
        await MultipartFile.fromFile(attachmentPath, filename: filename),
      ),
    );

    await _client.post(
      '${ApiPaths.mobileEmployeeRequests}/$requestId/upload',
      body: formData,
    );

    final message = response['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message.trim();
    }
    return 'تم إرسال طلب الفاتورة بنجاح';
  }

  Future<String> createGeneralRequest({
    required String title,
    required String description,
  }) async {
    final response = await _client.post(
      ApiPaths.mobileEmployeeRequests,
      body: {
        'type': 'GENERAL',
        'title': title,
        'description': description,
        'details': <String, dynamic>{},
      },
    );
    final message = response['message'];
    if (message is String && message.trim().isNotEmpty) return message.trim();
    return 'تم إرسال الطلب بنجاح';
  }

  int? _extractRequestId(Map<String, dynamic> response) {
    final direct = response['request_id'];
    if (direct is int) return direct;
    if (direct is String) return int.tryParse(direct);

    final nestedData = response['data'];
    if (nestedData is Map<String, dynamic>) {
      final nested = nestedData['request_id'];
      if (nested is int) return nested;
      if (nested is String) return int.tryParse(nested);
    }

    return null;
  }

  String _filenameFromPath(String path) {
    final normalized = path.replaceAll('\\\\', '/');
    final parts = normalized.split('/');
    if (parts.isEmpty) return 'invoice_attachment';
    return parts.last;
  }
}
