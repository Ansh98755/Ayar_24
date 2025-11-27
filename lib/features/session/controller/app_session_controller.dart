import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_session_controller.g.dart';

class AppSessionState {
  const AppSessionState({
    this.onboardingComplete = false,
    this.loggedIn = false,
    this.authToken,
  });

  final bool onboardingComplete;
  final bool loggedIn;
  final String? authToken;

  AppSessionState copyWith({
    bool? onboardingComplete,
    bool? loggedIn,
    Object? authToken = _sentinel,
  }) {
    return AppSessionState(
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      loggedIn: loggedIn ?? this.loggedIn,
      authToken:
          identical(authToken, _sentinel)
              ? this.authToken
              : authToken as String?,
    );
  }

  static const _sentinel = Object();
}

@Riverpod(keepAlive: true)
class AppSessionController extends _$AppSessionController {
  static const _onboardingKey = 'onboarding_complete';
  static const _loggedInKey = 'logged_in';
  static const _tokenKey = 'auth_token';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    final existing = _prefs;
    if (existing != null) return existing;
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    return prefs;
  }

  @override
  Future<AppSessionState> build() async {
    final prefs = await _getPrefs();
    final onboarding = prefs.getBool(_onboardingKey) ?? false;
    final loggedIn = prefs.getBool(_loggedInKey) ?? false;
    final token = prefs.getString(_tokenKey);
    return AppSessionState(
      onboardingComplete: onboarding,
      loggedIn: loggedIn,
      authToken: token,
    );
  }

  Future<void> markOnboardingComplete() async {
    final prefs = await _getPrefs();
    final current = state.valueOrNull;
    if (current?.onboardingComplete == true) return;
    await prefs.setBool(_onboardingKey, true);
    state = AsyncValue.data(
      AppSessionState(
        onboardingComplete: true,
        loggedIn: current?.loggedIn ?? false,
        authToken: current?.authToken,
      ),
    );
  }

  Future<void> markLoggedIn({String? token}) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_onboardingKey, true);
    await prefs.setBool(_loggedInKey, true);
    if (token != null && token.isNotEmpty) {
      await prefs.setString(_tokenKey, token);
    }
    final current = state.valueOrNull;
    state = AsyncValue.data(
      AppSessionState(
        onboardingComplete: true,
        loggedIn: true,
        authToken: token ?? current?.authToken,
      ),
    );
  }

  Future<void> setAuthToken(String token) async {
    final prefs = await _getPrefs();
    await prefs.setString(_tokenKey, token);
    final current = state.valueOrNull;
    state = AsyncValue.data(
      AppSessionState(
        onboardingComplete: current?.onboardingComplete ?? false,
        loggedIn: current?.loggedIn ?? false,
        authToken: token,
      ),
    );
  }

  Future<void> setAuthenticated(String token) async {
    await setAuthToken(token);
    await markLoggedIn();
  }

  Future<void> logout() async {
    final prefs = await _getPrefs();
    await prefs.setBool(_loggedInKey, false);
    await prefs.remove(_tokenKey);
    final onboarding = state.valueOrNull?.onboardingComplete ?? false;
    state = AsyncValue.data(
      AppSessionState(
        onboardingComplete: onboarding,
        loggedIn: false,
        authToken: null,
      ),
    );
  }
}
