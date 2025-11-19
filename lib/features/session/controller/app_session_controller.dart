import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_session_controller.g.dart';

class AppSessionState {
  const AppSessionState({
    this.onboardingComplete = false,
    this.loggedIn = false,
  });

  final bool onboardingComplete;
  final bool loggedIn;

  AppSessionState copyWith({bool? onboardingComplete, bool? loggedIn}) {
    return AppSessionState(
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      loggedIn: loggedIn ?? this.loggedIn,
    );
  }
}

@Riverpod(keepAlive: true)
class AppSessionController extends _$AppSessionController {
  static const _onboardingKey = 'onboarding_complete';
  static const _loggedInKey = 'logged_in';

  late SharedPreferences _prefs;

  @override
  Future<AppSessionState> build() async {
    _prefs = await SharedPreferences.getInstance();
    final onboarding = _prefs.getBool(_onboardingKey) ?? false;
    final loggedIn = _prefs.getBool(_loggedInKey) ?? false;
    return AppSessionState(onboardingComplete: onboarding, loggedIn: loggedIn);
  }

  Future<void> markOnboardingComplete() async {
    final current = state.valueOrNull;
    if (current?.onboardingComplete == true) return;
    await _prefs.setBool(_onboardingKey, true);
    state = AsyncValue.data(
      AppSessionState(
        onboardingComplete: true,
        loggedIn: current?.loggedIn ?? false,
      ),
    );
  }

  Future<void> markLoggedIn() async {
    await _prefs.setBool(_onboardingKey, true);
    await _prefs.setBool(_loggedInKey, true);
    state = const AsyncValue.data(
      AppSessionState(onboardingComplete: true, loggedIn: true),
    );
  }

  Future<void> logout() async {
    await _prefs.setBool(_loggedInKey, false);
    final onboarding = state.valueOrNull?.onboardingComplete ?? false;
    state = AsyncValue.data(
      AppSessionState(onboardingComplete: onboarding, loggedIn: false),
    );
  }
}
