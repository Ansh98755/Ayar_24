import 'package:ayar_app/features/auth/view/otp_verify_screen.dart';
import 'package:ayar_app/features/auth/view/quick_login_sheet.dart';
import 'package:ayar_app/features/kyc/view/kyc_screen.dart';
import 'package:ayar_app/features/main_screen/view/main_screen.dart';
import 'package:ayar_app/features/language/view/language_screen.dart';
import 'package:ayar_app/features/onboarding/view/onboarding_one_screen.dart';
import 'package:ayar_app/features/onboarding/view/onboarding_two_screen.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static const language = '/language';
  static const onboardingOne = '/ob1';
  static const onboardingTwo = '/ob2';
  static const loginSheet = '/loginSheet';
  static const otp = '/otp';
  static const kyc = '/kyc';
  static const main = '/main';

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Route<dynamic> onGenerateRoute(
    RouteSettings settings, {
    required LanguageController languageController,
  }) {
    Widget page;

    switch (settings.name) {
      case language:
        page = LanguageScreen(languageController: languageController);
        break;
      case onboardingOne:
        page = const OnboardingOneScreen();
        break;
      case onboardingTwo:
        page = OnboardingTwoScreen(router: this);
        break;
      case otp:
        final args = settings.arguments as OtpArguments?;
        if (args == null) {
          throw ArgumentError('OtpArguments required');
        }
        page = OtpVerifyScreen(
          phoneNumber: args.phoneNumber,
          inlineBoxes: args.inlineBoxes,
          router: this,
        );
        break;
      case kyc:
        final args = settings.arguments as KycArguments?;
        if (args == null) {
          throw ArgumentError('KycArguments required');
        }
        page = KycScreen(phoneNumber: args.phoneNumber);
        break;
      case main:
        page = const MainScreen();
        break;
      default:
        page = LanguageScreen(languageController: languageController);
    }

    return _slideRoute(page, settings);
  }

  PageRouteBuilder<dynamic> _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        final offsetTween = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero);
        return FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: offsetTween.animate(curve),
            child: child,
          ),
        );
      },
    );
  }

  Future<String?> openLoginSheet({
    required BuildContext context,
    String? initialPhone,
    VoidCallback? onSkip,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (sheetContext) {
        final sheet = QuickLoginSheet(
          initialPhone: initialPhone,
          onSkip: onSkip,
        );
        return AnimatedPadding(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: sheet,
        );
      },
    );
  }
}

class OtpArguments {
  const OtpArguments({
    required this.phoneNumber,
    this.inlineBoxes = true,
  });

  final String phoneNumber;
  final bool inlineBoxes;
}

class KycArguments {
  const KycArguments({required this.phoneNumber});

  final String phoneNumber;
}
