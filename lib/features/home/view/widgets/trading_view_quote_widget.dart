import 'package:ayar_app/widgets/ayar_shimmer.dart';
import 'package:ayar_app/features/home/model/metal_price_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    * { box-sizing: border-box; }
    html, body { margin: 0; padding: 0; background-color: transparent; width: 100%; height: 100%; min-height: 100%; overflow: hidden; }
    .tradingview-widget-container { width: 100%; height: 100%; min-height: 100%; overflow: hidden; display: flex; align-items: stretch; }
    .tradingview-widget-container__widget { flex: 1; min-width: 0; overflow: hidden; }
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
      "height": "100%"
    }
    </script>
  </div>
</body>
</html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    const cardHeight = 95.0;
    const contentHeight = 116.0;
    return SizedBox(
      height: cardHeight,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18.r),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            children: [
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return FittedBox(
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        height: contentHeight,
                        width: constraints.maxWidth,
                        child: WebViewWidget(controller: _controller),
                      ),
                    );
                  },
                ),
              ),
              if (_isLoading)
                Positioned.fill(
                  child: AyarShimmer.box(
                    width: double.infinity,
                    height: double.infinity,
                    radius: BorderRadius.circular(0),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
