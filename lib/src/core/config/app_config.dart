class AppConfig {
  const AppConfig._();

  // Keep this empty so the app opens the setup screen instead of trying a stale tunnel URL.
  static const String defaultBaseUrl = '';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static String normalizeBaseUrl(String value) {
    var normalized = value.trim();
    if (normalized.isEmpty) {
      return '';
    }

    // Remove invisible directional/zero-width characters that often come from copy/paste.
    normalized = normalized.replaceAll(
      RegExp(r'[\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]'),
      '',
    );

    // Accept host-only input like "nuzum.sbs" by defaulting to HTTPS.
    if (!normalized.contains('://')) {
      normalized = 'https://$normalized';
    }

    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty) {
      return '';
    }

    final scheme = uri.scheme.isEmpty ? 'https' : uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();
    final hasDefaultPort =
        (scheme == 'https' && uri.port == 443) ||
        (scheme == 'http' && uri.port == 80);
    final includePort = uri.hasPort && !hasDefaultPort;
    final portPart = includePort ? ':${uri.port}' : '';

    // Keep only the origin (scheme + host + optional port).
    return '$scheme://$host$portPart';
  }
}
