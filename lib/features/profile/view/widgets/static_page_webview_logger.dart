import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Centralized detailed logging for static page WebViews (About Us, Privacy, Terms).
///
/// Log format: `[WebView][Tag] event | key=value, ...`
/// - Tags: AboutUs, PrivacyPolicy, Terms, StaticPages, Build
/// - Events: initState, postFrameCallback, loadRequest, onPageStarted, onPageFinished,
///   onWebResourceError, onHttpError, _loadUrlIfNeeded, _reload, _buildContent branch
///
/// Filter logs with: `adb logcat | grep '\[WebView\]'` or `flutter run` and search for [WebView].
void logStaticPage(
  String tag,
  String event, {
  Map<String, dynamic>? data,
  Object? error,
}) {
  if (!kDebugMode) return;
  final buf = StringBuffer();
  buf.write('[WebView][$tag] $event');
  if (data != null && data.isNotEmpty) {
    buf.write(' | ');
    buf.write(data.entries.map((e) => '${e.key}=${e.value}').join(', '));
  }
  if (error != null) {
    buf.write(' | error=$error');
  }
  debugPrint(buf.toString());
}

void logPageStarted(String tag, String url) {
  logStaticPage(tag, 'onPageStarted', data: {'url': url});
}

void logPageFinished(String tag, String url) {
  logStaticPage(tag, 'onPageFinished', data: {'url': url});
}

void logWebResourceError(String tag, WebResourceError e) {
  logStaticPage(
    tag,
    'onWebResourceError',
    data: {
      'errorCode': e.errorCode,
      'description': e.description,
      'isForMainFrame': e.isForMainFrame,
      'errorType': e.errorType?.toString(),
      'url': e.url,
    },
  );
}

void logHttpError(String tag, HttpResponseError e) {
  logStaticPage(
    tag,
    'onHttpError',
    data: {
      'statusCode': e.response?.statusCode,
      'uri': e.response?.uri?.toString(),
    },
  );
}
