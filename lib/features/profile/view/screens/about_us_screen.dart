import 'package:ayar_app/features/profile/controller/static_pages_controller.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/features/profile/view/widgets/static_page_webview.dart';
import 'package:ayar_app/features/profile/view/widgets/static_page_webview_logger.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:webview_flutter/webview_flutter.dart';

const _kTag = 'AboutUs';

class AboutUsScreen extends ConsumerStatefulWidget {
  const AboutUsScreen({super.key});

  @override
  ConsumerState<AboutUsScreen> createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends ConsumerState<AboutUsScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _loadedUrl;
  String? _webViewLoadError;

  @override
  void initState() {
    super.initState();
    logStaticPage(_kTag, 'initState');
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AyarTheme.charcoal)
      ..setUserAgent(
        'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1',
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            logPageStarted(_kTag, url);
            if (mounted) {
              setState(() {
                _isLoading = true;
                _webViewLoadError = null;
              });
            }
          },
          onPageFinished: (url) {
            logPageFinished(_kTag, url);
            if (mounted) {
              setState(() => _isLoading = false);
              // Do NOT clear _webViewLoadError here: onPageFinished runs after
              // onWebResourceError/onHttpError, so we'd overwrite the error.
            }
          },
          onWebResourceError: (WebResourceError error) {
            logWebResourceError(_kTag, error);
            if (mounted && (error.isForMainFrame ?? true)) {
              setState(() {
                _isLoading = false;
                _webViewLoadError = _describeWebResourceError(error);
              });
            }
          },
          onHttpError: (HttpResponseError error) {
            logHttpError(_kTag, error);
            if (mounted) {
              setState(() {
                _isLoading = false;
                _webViewLoadError =
                    'Page returned error ${error.response?.statusCode ?? 'unknown'}';
              });
            }
          },
        ),
      );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      logStaticPage(_kTag, 'postFrameCallback: trigger load');
      ref.read(staticPagesControllerProvider.notifier).load();
    });
  }

  String _describeWebResourceError(WebResourceError error) {
    if (error.errorCode == -1 &&
        error.description.contains('ERR_CLEARTEXT_NOT_PERMITTED')) {
      return 'HTTP pages are blocked. The app must allow cleartext in Network Security Config.';
    }
    switch (error.errorCode) {
      case -2:
        return 'Host lookup failed. Check your connection.';
      case -6:
        return 'Connection timed out.';
      case -8:
        return 'Network unreachable.';
      case -10:
        return 'Host not found.';
      case -14:
        return 'Connection failed (SSL or timeout).';
      default:
        return error.description.isNotEmpty
            ? error.description
            : 'Failed to load page.';
    }
  }

  void _loadUrlIfNeeded(String url) {
    logStaticPage(_kTag, '_loadUrlIfNeeded', data: {
      'url': url,
      'currentLoaded': _loadedUrl,
      'skip': _loadedUrl == url || url.isEmpty,
    });
    if (_loadedUrl == url || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      logStaticPage(_kTag, '_loadUrlIfNeeded invalid URL', data: {'url': url});
      if (mounted) {
        setState(() => _webViewLoadError = 'Invalid URL');
      }
      return;
    }
    _loadedUrl = url;
    _webViewLoadError = null;
    logStaticPage(_kTag, 'loadRequest', data: {'uri': uri.toString()});
    _controller.loadRequest(uri);
  }

  Future<void> _reload() async {
    logStaticPage(_kTag, '_reload start');
    _loadedUrl = null;
    _webViewLoadError = null;
    await ref.read(staticPagesControllerProvider.notifier).load(force: true);
    if (!mounted) {
      logStaticPage(_kTag, '_reload abort: !mounted');
      return;
    }
    final state = ref.read(staticPagesControllerProvider);
    logStaticPage(_kTag, '_reload after fetch', data: {
      'hasData': state.data != null,
      'aboutUs': state.data?.aboutUs ?? '(null)',
    });
    if (state.data != null) {
      final url = state.data!.aboutUs;
      if (url.isNotEmpty) {
        _loadUrlIfNeeded(url);
      } else {
        logStaticPage(_kTag, '_reload skip: aboutUs empty');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(staticPagesControllerProvider);

    if (state.data != null && state.hasLoaded) {
      final url = state.data!.aboutUs;
      if (url.isNotEmpty && _loadedUrl != url) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          logStaticPage(_kTag, 'build postFrameCallback: schedule load', data: {'url': url});
          _loadUrlIfNeeded(url);
        });
      }
    }

    return ProfileSectionScaffold(
      title: 'About Us',
      iconAssetPath: 'assets/icons/profile/about_us.png',
      onRefresh: _reload,
      child: _buildContent(state),
    );
  }

  Widget _buildContent(StaticPagesState state) {
    if (state.loading && state.data == null) {
      logStaticPage(_kTag, '_buildContent branch', data: {'branch': 'loading'});
      return Center(
        child: CircularProgressIndicator(color: AyarTheme.gold),
      );
    }

    if (state.error != null && state.data == null) {
      logStaticPage(_kTag, '_buildContent branch', data: {'branch': 'api_error', 'error': state.error});
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: AyarTheme.danger, size: 48.w),
            SizedBox(height: 12.h),
            Text(
              'Unable to load content',
              style: AyarTheme.title.copyWith(fontSize: 20.sp),
            ),
            SizedBox(height: 6.h),
            Text(
              state.error!,
              style: AyarTheme.body.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            AyarButton(
              label: 'Retry',
              expanded: false,
              onPressed: _reload,
            ),
          ],
        ),
      );
    }

    if (state.data == null || state.data!.aboutUs.isEmpty) {
      logStaticPage(_kTag, '_buildContent branch', data: {'branch': 'no_data', 'hasData': state.data != null});
      return Center(
        child: Text(
          'No content available',
          style: AyarTheme.body.copyWith(color: Colors.white70),
        ),
      );
    }

    if (_webViewLoadError != null) {
      logStaticPage(_kTag, '_buildContent branch', data: {'branch': 'webview_error', 'error': _webViewLoadError});
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: AyarTheme.danger, size: 48.w),
            SizedBox(height: 12.h),
            Text(
              'Page failed to load',
              style: AyarTheme.title.copyWith(fontSize: 20.sp),
            ),
            SizedBox(height: 6.h),
            Text(
              _webViewLoadError!,
              style: AyarTheme.body.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            AyarButton(
              label: 'Retry',
              expanded: false,
              onPressed: _reload,
            ),
          ],
        ),
      );
    }

    logStaticPage(_kTag, '_buildContent branch', data: {'branch': 'webview', 'loading': _isLoading, 'loadedUrl': _loadedUrl});
    return Stack(
      children: [
        SizedBox.expand(
          child: buildStaticPageWebView(_controller),
        ),
        if (_isLoading)
          Container(
            color: AyarTheme.charcoal,
            child: Center(
              child: CircularProgressIndicator(color: AyarTheme.gold),
            ),
          ),
      ],
    );
  }
}
