import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RemoteLanguage {
  const RemoteLanguage({
    required this.id,
    required this.name,
    this.culture,
    this.seoCode,
  });

  final int id;
  final String name;
  final String? culture;
  final String? seoCode;

  factory RemoteLanguage.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['Id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;
    return RemoteLanguage(
      id: id,
      name: (json['name'] ?? json['Name'] ?? '') as String,
      culture: (json['languageCulture'] ?? json['culture']) as String?,
      seoCode: (json['uniqueSeoCode'] ?? json['seoCode']) as String?,
    );
  }

  bool matchesAppLang(AppLang lang) {
    final loweredName = name.toLowerCase();
    final loweredCulture = culture?.toLowerCase() ?? '';
    final loweredSeo = seoCode?.toLowerCase() ?? '';
    if (lang == AppLang.en) {
      return loweredName.contains('english') ||
          loweredCulture.startsWith('en') ||
          loweredSeo == 'en';
    } else {
      return loweredName.contains('arab') ||
          loweredCulture.startsWith('ar') ||
          loweredSeo == 'ar';
    }
  }
}

class LanguageRepository {
  LanguageRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<RemoteLanguage>> getAllLanguages() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getAllLanguages,
        queryParameters: const {'showHidden': 'false'},
      );
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(RemoteLanguage.fromJson)
            .toList();
      }
      if (data is Map<String, dynamic>) {
        final list = data['items'] ?? data['Items'] ?? data['languages'];
        if (list is List) {
          return list
              .whereType<Map<String, dynamic>>()
              .map(RemoteLanguage.fromJson)
              .toList();
        }
      }
      throw const ApiException('Unexpected response for GetAllLanguages');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load languages');
    }
  }

  /// Sets the backend working language based on an [AppLang] value.
  ///
  /// This will attempt to map the app language to a remote language record.
  /// If no match is found, it falls back to hard-coded IDs (1 = EN, 2 = AR).
  Future<void> setLanguage(AppLang lang) async {
    int languageId = lang == AppLang.en ? 1 : 2;
    try {
      final languages = await getAllLanguages();
      final match = languages.where((l) => l.matchesAppLang(lang)).toList();
      if (match.isNotEmpty) {
        languageId = match.first.id;
      }
    } catch (_) {
      // If we fail to fetch languages, fall back to defaults.
    }

    try {
      await _dio.post(ApiEndpoints.setLanguage(languageId));
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to set language');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final languageRepositoryProvider = Provider<LanguageRepository>(
  (ref) => LanguageRepository(ref),
);

