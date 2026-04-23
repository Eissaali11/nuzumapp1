import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/api_paths.dart';
import '../../../core/network/api_client.dart';
import '../models/account_profile.dart';

class AccountApi {
  AccountApi(this._client);

  final ApiClient _client;

  Future<AccountProfile> fetchAccountProfile() async {
    final response = await _client.get(ApiPaths.mobileEmployeeAccount);
    final data = _extractData(response);
    return AccountProfile.fromJson(data);
  }

  Future<AccountProfile> updateAccountProfile({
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
    final formData = FormData();

    void addText(String key, String? value) {
      if (value == null) return;
      formData.fields.add(MapEntry(key, value));
    }

    String formatDate(DateTime value) {
      final month = value.month.toString().padLeft(2, '0');
      final day = value.day.toString().padLeft(2, '0');
      return '${value.year}-$month-$day';
    }

    Future<void> addFile(String key, String? path) async {
      if (path == null || path.trim().isEmpty) return;
      final xFile = XFile(path.trim());
      final bytes = await xFile.readAsBytes();
      final filename = xFile.name.isNotEmpty ? xFile.name : 'upload.jpg';
      formData.files.add(
        MapEntry(key, MultipartFile.fromBytes(bytes, filename: filename)),
      );
    }

    addText('residence_details', residenceDetails);
    addText('residence_location_url', residenceLocationUrl);

    if (residenceExpiryDate != null) {
      addText('residence_expiry_date', formatDate(residenceExpiryDate));
    }
    if (licenseExpiryDate != null) {
      addText('license_expiry_date', formatDate(licenseExpiryDate));
    }
    addText('replace_housing_images', replaceHousingImages ? 'true' : 'false');
    if (removeHousingImageUrls.isNotEmpty) {
      addText('remove_housing_images', removeHousingImageUrls.join(','));
    }

    await addFile('personal_image', personalImagePath);
    await addFile('passport_image', passportImagePath);
    await addFile('identity_image', identityImagePath);
    await addFile('license_image', licenseImagePath);

    for (final path in housingImagePaths) {
      final cleaned = path.trim();
      if (cleaned.isEmpty) continue;
      final xFile = XFile(cleaned);
      final bytes = await xFile.readAsBytes();
      final filename = xFile.name.isNotEmpty ? xFile.name : 'upload.jpg';
      formData.files.add(
        MapEntry(
          'housing_images',
          MultipartFile.fromBytes(bytes, filename: filename),
        ),
      );
    }

    final response = await _client.post(
      ApiPaths.mobileEmployeeAccountUpdate,
      body: formData,
    );

    final data = _extractData(response);
    return AccountProfile.fromJson(data);
  }

  Map<String, dynamic> _extractData(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) {
      return data;
    }
    return response;
  }
}
