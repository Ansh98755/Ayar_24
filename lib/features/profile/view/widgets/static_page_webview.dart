import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

void _logWebViewBuild(bool android, bool hybrid) {
  if (!kDebugMode) return;
  debugPrint(
    '[WebView][Build] platform=${android ? "Android" : "iOS"} '
    'hybridComposition=$hybrid',
  );
}

/// Builds a [WebViewWidget] that uses hybrid composition on Android to fix
/// blank/not-rendering WebView issues (e.g. "Did not find frame").
Widget buildStaticPageWebView(WebViewController controller) {
  if (WebViewPlatform.instance is AndroidWebViewPlatform) {
    _logWebViewBuild(true, true);
    final params = AndroidWebViewWidgetCreationParams
        .fromPlatformWebViewWidgetCreationParams(
      PlatformWebViewWidgetCreationParams(controller: controller.platform),
      displayWithHybridComposition: true,
    );
    return WebViewWidget.fromPlatformCreationParams(params: params);
  }
  _logWebViewBuild(false, false);
  return WebViewWidget(controller: controller);
}
