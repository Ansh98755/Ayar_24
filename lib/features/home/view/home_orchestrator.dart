import 'package:ayar_app/features/auth/repository/auth_repository.dart';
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
  bool _tokenValidated = false;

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
      next.whenData((session) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // Defer handling so we don't modify providers during build.
          _handleSessionState(session);
        });
      });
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
      // If we have a stored token, validate it once on startup.
      if (!_tokenValidated) {
        final token = session.authToken;
        if (token != null && token.isNotEmpty) {
          final authRepo = ref.read(authRepositoryProvider);
          try {
            final result = await authRepo.validateToken(token);
            if (!result.valid) {
              await ref.read(appSessionControllerProvider.notifier).logout();
              return;
            }
          } catch (_) {
            // If validation fails due to network/API error, treat as logged out.
            await ref.read(appSessionControllerProvider.notifier).logout();
            return;
          }
        }
        if (mounted) {
          setState(() => _tokenValidated = true);
        }
      }
      if (_lastDestination == AppRouter.main) return;
      _lastDestination = AppRouter.main;
      navigator.pushNamedAndRemoveUntil(AppRouter.main, (route) => false);
      return;
    }

    if (session.onboardingComplete) {
      // If we've already navigated into the login / OTP / KYC flow,
      // don't reopen the login sheet on further state updates.
      if (_lastDestination == 'login' || _lastDestination == AppRouter.kyc) {
        return;
      }
      if (_loginSheetOpen) return;
      _lastDestination = 'login';
      final context = widget.router.navigatorKey.currentContext;
      if (context == null) return;
      _loginSheetOpen = true;
      final loginResult = await widget.router.openLoginSheet(
        context: context,
        onSkip: () => _handleSkipToMain(context),
      );
      _loginSheetOpen = false;
      if (loginResult == null) return;
      if (!loginResult.kycRequired) return;
      _lastDestination = AppRouter.kyc;
      navigator.pushNamed(
        AppRouter.kyc,
        arguments: KycArguments(phoneNumber: loginResult.phoneNumber),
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
