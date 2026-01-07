/// Utility functions for URL handling
class UrlHelper {
  /// Base URL for the Ayar backend.
  /// Matches the base URL from dio_client.dart
  static const String baseUrl = String.fromEnvironment(
    'AYAR_API_BASE_URL',
    defaultValue: 'https://qaayar24gold.consulttechies.com',
  );

  /// Constructs a full URL from a relative or absolute URL.
  /// 
  /// If the URL is already absolute (starts with http:// or https://), returns it as-is.
  /// If the URL is relative (starts with /), prepends the base URL.
  /// 
  /// Example:
  /// - '/download/getfileupload/abc123' -> 'https://qaayar24gold.consulttechies.com/download/getfileupload/abc123'
  /// - 'https://example.com/image.png' -> 'https://example.com/image.png' (unchanged)
  static String buildFullUrl(String? url) {
    if (url == null || url.isEmpty) {
      return '';
    }

    // If URL is already absolute (starts with http:// or https://), return as-is
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }

    // If URL is relative (starts with /), prepend base URL
    if (url.startsWith('/')) {
      return '$baseUrl$url';
    }

    // If URL doesn't start with /, assume it's relative and add base URL with /
    return '$baseUrl/$url';
  }
}

