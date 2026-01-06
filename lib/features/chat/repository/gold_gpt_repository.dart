import 'dart:io';

import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/chat/model/gold_gpt_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// GoldGPT API base URL
/// Override at build time with:
/// `--dart-define=GOLDGPT_API_BASE_URL=https://your-goldgpt-api-host`
const String _goldGptBaseUrl = String.fromEnvironment(
  'GOLDGPT_API_BASE_URL',
  defaultValue: 'https://backend.altiberalkuwaiti.com',
);

class GoldGptRepository {
  GoldGptRepository(this._ref);

  final Ref _ref;

  /// Get a Dio instance for GoldGPT API (may use different base URL)
  Dio get _dio {
    final baseDio = _ref.read(dioProvider);
    // Check if we need a different base URL for GoldGPT
    final currentBaseUrl = baseDio.options.baseUrl;
    // If base URLs are different, create a new instance
    if (currentBaseUrl != _goldGptBaseUrl && _goldGptBaseUrl.isNotEmpty) {
      // Create a new Dio instance with GoldGPT base URL
      final options = baseDio.options.copyWith(baseUrl: _goldGptBaseUrl);
      final dio = Dio(options);
      // Copy interceptors from base Dio (but skip auth if needed for external API)
      dio.interceptors.addAll(baseDio.interceptors);
      return dio;
    }
    // Use the same Dio instance if base URLs match
    return baseDio;
  }

  /// Send a chat message to GoldGPT
  Future<ChatMessageResponse> sendChatMessage(
    SendChatMessageRequest request, {
    File? imageFile,
  }) async {
    try {
      // If image file is provided, use multipart form data
      if (imageFile != null && await imageFile.exists()) {
        final formData = FormData.fromMap({
          'message': request.message,
          if (request.sessionId != null) 'session_id': request.sessionId,
          'image': await MultipartFile.fromFile(
            imageFile.path,
            filename: imageFile.path.split('/').last,
          ),
        });

        final response = await _dio.post(
          ApiEndpoints.goldGptChat,
          data: formData,
        );
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return ChatMessageResponse.fromJson(data);
        }
        throw const ApiException('Unexpected response for SendChatMessage');
      } else {
        // Regular JSON request without image
        final response = await _dio.post(
          ApiEndpoints.goldGptChat,
          data: request.toJson(),
        );
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return ChatMessageResponse.fromJson(data);
        }
        throw const ApiException('Unexpected response for SendChatMessage');
      }
    } on DioException catch (e) {
      debugPrint('Error sending chat message: ${e.message}');
      debugPrint('Response: ${e.response?.data}');
      throw _wrapDioError(e, fallback: 'Failed to send chat message');
    } catch (e, stackTrace) {
      debugPrint('Unexpected error in sendChatMessage: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Get chat history (all sessions)
  Future<ChatHistoryResponse> getChatHistory() async {
    try {
      final response = await _dio.get(ApiEndpoints.goldGptChatHistory);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return ChatHistoryResponse.fromJson(data);
      }
      throw const ApiException('Unexpected response for GetChatHistory');
    } on DioException catch (e) {
      debugPrint('Error getting chat history: ${e.message}');
      debugPrint('Response: ${e.response?.data}');
      throw _wrapDioError(e, fallback: 'Failed to load chat history');
    } catch (e, stackTrace) {
      debugPrint('Unexpected error in getChatHistory: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Get a specific chat session with all messages
  Future<ChatSessionResponse> getChatSession(String sessionId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.goldGptChatSession(sessionId),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return ChatSessionResponse.fromJson(data);
      }
      throw const ApiException('Unexpected response for GetChatSession');
    } on DioException catch (e) {
      debugPrint('Error getting chat session: ${e.message}');
      debugPrint('Response: ${e.response?.data}');
      throw _wrapDioError(e, fallback: 'Failed to load chat session');
    } catch (e, stackTrace) {
      debugPrint('Unexpected error in getChatSession: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = (e.response?.data is Map &&
            (e.response?.data as Map)['message'] is String)
        ? (e.response?.data as Map)['message'] as String
        : e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final goldGptRepositoryProvider = Provider<GoldGptRepository>(
  (ref) => GoldGptRepository(ref),
);

