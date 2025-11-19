import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/language/controller/language_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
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
  bool _loginSheetOpen = false;
  String? _lastDestination;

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
    ref.listen<AsyncValue<AppSessionState>>(appSessionControllerProvider, (
      previous,
      next,
    ) {
      next.whenData(_handleSessionState);
    });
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

  Future<void> _handleSessionState(AppSessionState session) async {
    final navigator = widget.router.navigatorKey.currentState;
    if (navigator == null) return;

    if (session.loggedIn) {
      if (_lastDestination == AppRouter.main) return;
      _lastDestination = AppRouter.main;
      navigator.pushNamedAndRemoveUntil(AppRouter.main, (route) => false);
      return;
    }

    if (session.onboardingComplete) {
      if (_loginSheetOpen) return;
      _lastDestination = 'login';
      final context = widget.router.navigatorKey.currentContext;
      if (context == null) return;
      _loginSheetOpen = true;
      final phone = await widget.router.openLoginSheet(
        context: context,
        onSkip: () => _handleSkipToMain(context),
      );
      _loginSheetOpen = false;
      if (phone == null) return;
      ref
          .read(authFlowControllerProvider.notifier)
          .initializeOtpFlow(phoneNumber: phone, inlineBoxes: true);
      navigator.pushNamed(
        AppRouter.otp,
        arguments: OtpArguments(phoneNumber: phone, inlineBoxes: true),
      );
      return;
    }

    if (_lastDestination == AppRouter.language) return;
    _lastDestination = AppRouter.language;
    navigator.pushNamedAndRemoveUntil(AppRouter.language, (route) => false);
  }

  void _handleSkipToMain(BuildContext context) {
    ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRouter.main, (route) => false);
  }
}
