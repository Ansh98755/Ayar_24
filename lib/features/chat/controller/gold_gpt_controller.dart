import 'dart:io';
import 'dart:math';

import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/features/chat/model/gold_gpt_models.dart';
import 'package:ayar_app/features/chat/repository/gold_gpt_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _generateId() {
  return '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(10000)}';
}

String _generateSessionId() {
  return 'session_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(100000)}';
}

// Chat Message Model for UI
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.chart,
    this.image,
    this.search,
    this.timestamp,
    this.isLoading = false,
    this.userImagePath, // Local file path for user-uploaded images
  });

  final String id;
  final String role; // 'user' or 'assistant'
  final String content;
  final ChartDataDto? chart;
  final ImageDataDto? image;
  final SearchDataDto? search;
  final String? timestamp;
  final bool isLoading;
  final String? userImagePath; // For displaying user-uploaded images

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';

  ChatMessage copyWith({
    String? id,
    String? role,
    String? content,
    ChartDataDto? chart,
    ImageDataDto? image,
    SearchDataDto? search,
    String? timestamp,
    bool? isLoading,
    String? userImagePath,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      role: role ?? this.role,
      content: content ?? this.content,
      chart: chart ?? this.chart,
      image: image ?? this.image,
      search: search ?? this.search,
      timestamp: timestamp ?? this.timestamp,
      isLoading: isLoading ?? this.isLoading,
      userImagePath: userImagePath ?? this.userImagePath,
    );
  }
}

class GoldGptState {
  const GoldGptState({
    this.messages = const [],
    this.sessionId,
    this.loading = false,
    this.errorMessage,
    this.chatHistory = const [],
    this.loadingHistory = false,
  });

  final List<ChatMessage> messages;
  final String? sessionId;
  final bool loading;
  final String? errorMessage;
  final List<ChatSessionInfo> chatHistory;
  final bool loadingHistory;

  GoldGptState copyWith({
    List<ChatMessage>? messages,
    String? sessionId,
    bool? loading,
    Object? errorMessage = _sentinel,
    List<ChatSessionInfo>? chatHistory,
    bool? loadingHistory,
  }) {
    return GoldGptState(
      messages: messages ?? this.messages,
      sessionId: sessionId ?? this.sessionId,
      loading: loading ?? this.loading,
      errorMessage:
          identical(errorMessage, _sentinel) ? this.errorMessage : errorMessage as String?,
      chatHistory: chatHistory ?? this.chatHistory,
      loadingHistory: loadingHistory ?? this.loadingHistory,
    );
  }

  static const _sentinel = Object();
}

class GoldGptController extends StateNotifier<GoldGptState> {
  GoldGptController(this._ref) : super(const GoldGptState()) {
    _generateSessionId();
  }

  final Ref _ref;

  GoldGptRepository get _repo => _ref.read(goldGptRepositoryProvider);

  void _ensureSessionId() {
    if (state.sessionId == null) {
      state = state.copyWith(sessionId: _generateSessionId());
    }
  }

  /// Send a message to GoldGPT
  Future<void> sendMessage(String message, {String? imagePath}) async {
    if (message.trim().isEmpty && imagePath == null) return;
    if (state.loading) return;

    // Generate session ID if not exists
    _ensureSessionId();

    // Add user message with image if provided
    final userMessage = ChatMessage(
      id: _generateId(),
      role: 'user',
      content: message.trim(),
      userImagePath: imagePath,
      timestamp: DateTime.now().toIso8601String(),
    );

    // Add loading assistant message
    final loadingMessage = ChatMessage(
      id: _generateId(),
      role: 'assistant',
      content: '',
      isLoading: true,
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage, loadingMessage],
      loading: true,
      errorMessage: null,
    );

    try {
      File? imageFile;
      if (imagePath != null) {
        imageFile = File(imagePath);
        if (!await imageFile.exists()) {
          imageFile = null;
        }
      }

      final response = await _repo.sendChatMessage(
        SendChatMessageRequest(
          message: message.trim(),
          sessionId: state.sessionId,
        ),
        imageFile: imageFile,
      );

      // Update loading message with actual response
      final assistantMessage = ChatMessage(
        id: loadingMessage.id,
        role: 'assistant',
        content: response.response,
        chart: response.chart,
        image: response.image,
        search: response.search,
        timestamp: response.timestamp ?? DateTime.now().toIso8601String(),
        isLoading: false,
      );

      // Update session ID if provided
      final updatedSessionId = response.sessionId ?? state.sessionId;

      state = state.copyWith(
        messages: [
          ...state.messages.where((m) => m.id != loadingMessage.id),
          assistantMessage,
        ],
        sessionId: updatedSessionId,
        loading: false,
        errorMessage: null,
      );
    } catch (e) {
      // Remove loading message and show error
      state = state.copyWith(
        messages: state.messages.where((m) => m.id != loadingMessage.id).toList(),
        loading: false,
        errorMessage: e is ApiException ? e.message : e.toString(),
      );
      debugPrint('Error sending message: $e');
    }
  }

  /// Load chat history
  Future<void> loadChatHistory() async {
    if (state.loadingHistory) return;

    state = state.copyWith(loadingHistory: true);

    try {
      final history = await _repo.getChatHistory();
      state = state.copyWith(
        chatHistory: history.sessions,
        loadingHistory: false,
      );
    } catch (e) {
      state = state.copyWith(
        loadingHistory: false,
        errorMessage: e is ApiException ? e.message : e.toString(),
      );
      debugPrint('Error loading chat history: $e');
    }
  }

  /// Load a specific chat session
  Future<void> loadChatSession(String sessionId) async {
    if (state.loading) return;
    
    // Validate session ID - don't try to load null or empty session IDs
    if (sessionId.isEmpty ||
        sessionId.toLowerCase() == 'null' ||
        sessionId.trim().isEmpty) {
      debugPrint('Invalid session ID: $sessionId');
      state = state.copyWith(
        errorMessage: 'Invalid session ID. Starting a new chat.',
      );
      // Clear and start new session instead
      clearChat();
      return;
    }

    state = state.copyWith(loading: true, errorMessage: null);

    try {
      final session = await _repo.getChatSession(sessionId);
      final messages = session.messages.map((msg) {
        return ChatMessage(
          id: _generateId(),
          role: msg.role,
          content: msg.content,
          chart: msg.chart,
          image: msg.image,
          timestamp: session.timestamp,
        );
      }).toList();

      state = state.copyWith(
        messages: messages,
        sessionId: sessionId,
        loading: false,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        errorMessage: e is ApiException ? e.message : e.toString(),
      );
      debugPrint('Error loading chat session: $e');
      
      // If session not found, show user-friendly message and start new chat
      if (e is ApiException && e.statusCode == 404) {
        state = state.copyWith(
          errorMessage: 'Session not found. Starting a new chat.',
        );
        // Clear and start new session after a delay
        Future.delayed(const Duration(seconds: 2), () {
          clearChat();
        });
      }
    }
  }

  /// Clear current chat and start new session
  void clearChat() {
    state = state.copyWith(
      messages: [],
      sessionId: _generateSessionId(),
      errorMessage: null,
    );
  }

  /// Add a message manually (for testing or initial messages)
  void addMessage(ChatMessage message) {
    state = state.copyWith(
      messages: [...state.messages, message],
    );
  }
}

final goldGptControllerProvider =
    StateNotifierProvider<GoldGptController, GoldGptState>((ref) {
  return GoldGptController(ref);
});

