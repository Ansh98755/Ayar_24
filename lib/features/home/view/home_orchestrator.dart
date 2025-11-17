import 'package:ayar_app/features/language/controller/language_controller.dart';
import 'package:ayar_app/features/splash/view/splash_screen.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeOrchestrator extends ConsumerStatefulWidget {
  const HomeOrchestrator({super.key, required this.router});

  final AppRouter router;

  @override
  ConsumerState<HomeOrchestrator> createState() => _HomeOrchestratorState();
}

class _HomeOrchestratorState extends ConsumerState<HomeOrchestrator> {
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
    final lang = ref.watch(languageControllerProvider);
    final navigator = Directionality(
      textDirection: lang.textDirection,
      child: WillPopScope(
        onWillPop: () async {
          final navState = widget.router.navigatorKey.currentState;
          if (navState != null && navState.canPop()) {
            navState.pop();
            return false;
          }
          return true;
        },
        child: Navigator(
          key: widget.router.navigatorKey,
          initialRoute: AppRouter.language,
          onGenerateRoute: widget.router.onGenerateRoute,
        ),
      ),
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
