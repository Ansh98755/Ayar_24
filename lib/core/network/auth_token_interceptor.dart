import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Attaches the stored auth token to outgoing requests if not already present.
class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor(this._readToken);

  final String? Function() _readToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _readToken();
    final hasAuthHeader =
        options.headers.keys.any((key) => key.toLowerCase() == 'authorization');
    if (!hasAuthHeader && token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }
}

final authTokenInterceptorProvider = Provider<Interceptor>((ref) {
  String? readToken() {
    final session = ref.read(appSessionControllerProvider);
    return session.valueOrNull?.authToken;
  }

  return AuthTokenInterceptor(readToken);
});
