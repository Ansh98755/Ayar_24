import 'package:ayar_app/features/splash/view/splash_screen.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:flutter/material.dart';

class HomeOrchestrator extends StatefulWidget {
  const HomeOrchestrator({
    super.key,
    required this.router,
    required this.languageController,
  });

  final AppRouter router;
  final LanguageController languageController;

  @override
  State<HomeOrchestrator> createState() => _HomeOrchestratorState();
}

class _HomeOrchestratorState extends State<HomeOrchestrator> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final navigator = ValueListenableBuilder<AppLang>(
      valueListenable: widget.languageController,
      builder: (context, lang, _) {
        return Directionality(
          textDirection: lang.textDirection,
          child: Navigator(
            key: widget.router.navigatorKey,
            initialRoute: AppRouter.language,
            onGenerateRoute: (settings) => widget.router.onGenerateRoute(
              settings,
              languageController: widget.languageController,
            ),
          ),
        );
      },
    );

    return Stack(
      children: [
        navigator,
        IgnorePointer(
          ignoring: !_showSplash,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: _showSplash ? 1 : 0,
            child: const SplashScreen(),
          ),
        ),
      ],
    );
  }
}
