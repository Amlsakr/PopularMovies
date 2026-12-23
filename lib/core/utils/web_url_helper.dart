import 'package:url_launcher/url_launcher.dart';

abstract final class WebUrlHelper {
  static final RegExp _schemePrefixPattern = RegExp(
    r'^[a-zA-Z][a-zA-Z0-9+.-]*:',
  );

  static Uri? parseValidWebUri(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    // Reject non-hierarchical schemes (e.g. javascript:, mailto:, tel:) before
    // attempting to prepend https://.
    if (!trimmed.contains('://') && _schemePrefixPattern.hasMatch(trimmed)) {
      return null;
    }

    final normalized = trimmed.contains('://') ? trimmed : 'https://$trimmed';
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return null;
    if (!uri.host.contains('.') ||
        uri.host.startsWith('.') ||
        uri.host.endsWith('.')) {
      return null;
    }
    if (!uri.isScheme('http') && !uri.isScheme('https')) return null;
    return uri;
  }

  static Uri? resolveMediaWebUri({
    required String? homepage,
    required int mediaId,
    required String fallbackPrefix,
  }) {
    final homepageUri = parseValidWebUri(homepage);
    if (homepageUri != null) return homepageUri;

    if (mediaId > 0) {
      return Uri.tryParse('$fallbackPrefix$mediaId');
    }
    return null;
  }

  static Future<bool> launchExternalUri(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
