import '../../../core/constants/api_paths.dart';
import '../../../core/localization/locale_text.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_exceptions.dart';
import '../models/auth_tokens.dart';
import '../models/user_profile.dart';

class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  static const Map<String, String> _digitMap = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
  };

  String _normalizeDigits(String value) {
    var normalized = value;
    _digitMap.forEach((key, replacement) {
      normalized = normalized.replaceAll(key, replacement);
    });
    return normalized.trim();
  }

  String _normalizeNationalId(String value) {
    return _normalizeDigits(
      value,
    ).replaceAll(' ', '').replaceAll('-', '').replaceAll('_', '');
  }

  Future<AuthTokens> login({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = _normalizeNationalId(username);
    final normalizedPassword = _normalizeNationalId(password);

    final response = await _client.post(
      ApiPaths.mobileAuthLogin,
      body: {
        'employee_id': normalizedUsername,
        'national_id': normalizedPassword,
      },
    );

    final data = _extractData(response);
    final tokens = AuthTokens.fromJson(data);
    if (!tokens.isValid) {
      throw ApiException(
        localeText(
          ar: 'لم يتم استلام بيانات الجلسة من الخادم.',
          en: 'Session tokens were not returned by the server.',
        ),
      );
    }
    return tokens;
  }

  Future<AuthTokens> refresh(String refreshToken) async {
    final response = await _client.post(
      ApiPaths.mobileAuthRefresh,
      body: {'refresh_token': refreshToken},
    );

    final data = _extractData(response);
    final tokens = AuthTokens.fromJson(data);
    if (!tokens.isValid) {
      throw ApiException(
        localeText(ar: 'تعذر تحديث الجلسة.', en: 'Unable to refresh session.'),
      );
    }
    return tokens;
  }

  Future<UserProfile> me() async {
    final response = await _client.post(ApiPaths.mobileAuthMe, body: {});
    return parseProfile(response);
  }

  UserProfile parseProfile(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) {
      final employee = data['employee'];
      if (employee is Map<String, dynamic>) {
        return UserProfile.fromJson(employee);
      }
      return UserProfile.fromJson(data);
    }

    final user = response['user'];
    if (user is Map<String, dynamic>) {
      return UserProfile.fromJson(user);
    }

    return UserProfile.fromJson(response);
  }

  Map<String, dynamic> _extractData(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) {
      return data;
    }
    return response;
  }
}
