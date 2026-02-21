import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TradingViewQuoteWidget extends StatefulWidget {
  const TradingViewQuoteWidget({
    super.key,
    required this.data,
    required this.metal,
  });

  final MetalDashboardData data;
  final MetalType metal;

  @override
  State<TradingViewQuoteWidget> createState() => _TradingViewQuoteWidgetState();
}

class _TradingViewQuoteWidgetState extends State<TradingViewQuoteWidget> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final symbol = widget.metal == MetalType.gold ? 'TVC:GOLD' : 'TVC:SILVER';

    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(const Color(0x00000000))
          ..setNavigationDelegate(
            NavigationDelegate(
              onNavigationRequest: (request) {
                return NavigationDecision.navigate;
              },
              onPageFinished: (url) async {
                // Add a small delay to allow the widget script to execute and render
                await Future.delayed(const Duration(milliseconds: 800));
                if (mounted) {
                  setState(() {
                    _isLoading = false;
                  });
                }
              },
            ),
          )
          ..loadHtmlString(_buildHtml(symbol));
  }

  String _buildHtml(String symbol) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body { margin: 0; padding: 0; background-color: transparent; }
    .tradingview-widget-container { width: 100%; height: 100%; }
  </style>
</head>
<body>
  <div class="tradingview-widget-container">
    <div class="tradingview-widget-container__widget"></div>
    <script type="text/javascript" src="https://s3.tradingview.com/external-embedding/embed-widget-single-quote.js" async>
    {
      "symbol": "$symbol",
      "colorTheme": "light",
      "isTransparent": false,
      "locale": "en",
      "width": "100%",
      "height": "75%"
    }
    </script>
  </div>
</body>
</html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 65,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE1E3E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_isLoading)
                Positioned.fill(
                  child: AyarShimmer.box(
                    width: double.infinity,
                    height: double.infinity,
                    radius: BorderRadius.circular(
                      0,
                    ), // ClipRRect handles radius
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
