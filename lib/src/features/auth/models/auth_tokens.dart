class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    final rawAccessToken =
        json['access_token'] ?? json['accessToken'] ?? json['token'] ?? '';
    final rawRefreshToken = json['refresh_token'] ?? json['refreshToken'] ?? '';

    return AuthTokens(
      accessToken: rawAccessToken.toString(),
      refreshToken: rawRefreshToken.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'access_token': accessToken, 'refresh_token': refreshToken};
  }

  bool get isValid => accessToken.isNotEmpty;
}
