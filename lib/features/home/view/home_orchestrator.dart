import 'package:ayar_app/features/auth/controller/auth_flow_controller.dart';
import 'package:ayar_app/features/auth/repository/auth_repository.dart';
import 'package:ayar_app/features/chat/controller/gold_gpt_controller.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/device/service/device_registration_service.dart';
import 'package:ayar_app/features/kyc/controller/kyc_controller.dart';
import 'package:ayar_app/features/language/controller/language_controller.dart';
import 'package:ayar_app/features/profile/controller/address_controller.dart';
import 'package:ayar_app/features/profile/controller/ayar24_accounts_controller.dart';
import 'package:ayar_app/features/profile/controller/bank_accounts_controller.dart';
import 'package:ayar_app/features/profile/controller/customer_info_controller.dart';
import 'package:ayar_app/features/profile/controller/delivery_delegates_controller.dart';
import 'package:ayar_app/features/profile/controller/order_controller.dart';
import 'package:ayar_app/features/profile/controller/verification_status_controller.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/features/splash/view/splash_screen.dart';
import 'package:ayar_app/features/vault/controller/vault_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeOrchestrator extends ConsumerStatefulWidget {
  const HomeOrchestrator({super.key, required this.router});

  final AppRouter router;

  @override
  ConsumerState<HomeOrchestrator> createState() => _HomeOrchestratorState();
}

class _HomeOrchestratorState extends ConsumerState<HomeOrchestrator> {
  bool _minimumSplashDone = false;
  String? _lastDestination;
  bool _tokenValidated = false;
  String? _lastPrefetchedToken;

  @override
  void initState() {
    super.initState();
    // Register device in background on app startup
    _registerDeviceOnStartup();
    Future<void>.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() => _minimumSplashDone = true);
      }
    });
  }

  /// Register device in background when app starts
  /// This runs asynchronously and won't block the UI
  void _registerDeviceOnStartup() {
    // Run in background without awaiting - don't block app startup
    ref.read(deviceRegistrationServiceProvider).registerDeviceIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(appSessionControllerProvider);

    ref.listen<AsyncValue<AppSessionState>>(appSessionControllerProvider, (
      previous,
      next,
    ) {
      final prevSession = previous?.valueOrNull;
      next.whenData((session) {
        if (prevSession?.loggedIn == true && !session.loggedIn) {
          _tokenValidated = false;
          _lastPrefetchedToken = null;
          _clearUserData();
        }
        _handleSessionState(session);
      });
    });

    final lang = ref.watch(languageControllerProvider);

    // Determine initial route based on session state
    // Only show language screen if onboarding is not complete
    final initialRoute = sessionAsync.when(
      data: (session) {
        if (session.loggedIn) {
          return AppRouter.main;
        }
        if (session.onboardingComplete) {
          // For existing users, go to main and allow guest access.
          return AppRouter.main;
        }
        // Only new users (onboarding not complete) should see language screen
        return AppRouter.language;
      },
      loading: () => AppRouter.language, // Show language while loading
      error: (_, __) => AppRouter.language, // Show language on error
    );

    final session = sessionAsync.valueOrNull;
    final sessionLoading =
        sessionAsync.isLoading && sessionAsync.valueOrNull == null;
    final tokenValidationPending =
        session?.loggedIn == true && !_tokenValidated;
    final showSplash =
        !_minimumSplashDone || sessionLoading || tokenValidationPending;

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
          initialRoute: initialRoute,
          onGenerateRoute: widget.router.onGenerateRoute,
        ),
      ),
    );

    return Stack(
      children: [
        navigator,
        IgnorePointer(
          ignoring: !showSplash,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: showSplash ? 1 : 0,
            child: const SplashScreen(),
          ),
        ),
      ],
    );
  }

  void _clearUserData() {
    ref.invalidate(vaultControllerProvider);
    ref.invalidate(cartControllerProvider);
    ref.invalidate(customerInfoControllerProvider);
    ref.invalidate(orderListControllerProvider);
    ref.invalidate(orderDetailsControllerProvider);
    ref.invalidate(bankAccountsControllerProvider);
    ref.invalidate(deliveryDelegatesControllerProvider);
    ref.invalidate(addressControllerProvider);
    ref.invalidate(verificationStatusControllerProvider);
    ref.invalidate(goldGptControllerProvider);
    ref.invalidate(kycControllerProvider);
    ref.invalidate(authFlowControllerProvider);
  }

  void _prefetchUserData(AppSessionState session) {
    final token = session.authToken;
    if (token == null || token.isEmpty) return;
    if (_lastPrefetchedToken == token) return;
    _lastPrefetchedToken = token;
    ref.read(vaultControllerProvider.notifier).load(force: true);
    ref.read(customerInfoControllerProvider.notifier).load(force: true);
    ref.read(verificationStatusControllerProvider.notifier).load(force: true);
    ref.read(cartControllerProvider).loadCart();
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
      _prefetchUserData(session);
      // Register device after successful login
      ref.read(deviceRegistrationServiceProvider).registerDevice();
      if (_lastDestination == AppRouter.main) return;
      _lastDestination = AppRouter.main;
      navigator.pushNamedAndRemoveUntil(AppRouter.main, (route) => false);
      return;
    }

    if (session.onboardingComplete) {
      // For existing users, land on main and let them opt-in to login.
      if (_lastDestination == AppRouter.main) return;
      _lastDestination = AppRouter.main;
      navigator.pushNamedAndRemoveUntil(AppRouter.main, (route) => false);
      return;
    }

    // Only show language screen for new users (onboarding not complete)
    if (_lastDestination == AppRouter.language) return;
    _lastDestination = AppRouter.language;
    navigator.pushNamedAndRemoveUntil(AppRouter.language, (route) => false);
  }
}
