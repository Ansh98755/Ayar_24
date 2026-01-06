// Helper functions for parsing

double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

bool _bool(dynamic value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final lower = value.toLowerCase();
    return lower == 'true' || lower == '1' || lower == 'yes';
  }
  return false;
}

String? _string(dynamic value) => value?.toString();

// Send Chat Message Request
class SendChatMessageRequest {
  const SendChatMessageRequest({
    required this.message,
    this.sessionId,
    this.imageFile,
  });

  final String message;
  final String? sessionId;
  final String? imageFile; // Base64 encoded image or file path

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      if (sessionId != null) 'session_id': sessionId,
      if (imageFile != null) 'image': imageFile,
    };
  }
}

// Chart Data DTO
class ChartDataDto {
  const ChartDataDto({
    this.x,
    this.y,
    this.type,
    this.title,
  });

  final List<String>? x;
  final List<double>? y;
  final String? type;
  final String? title;

  factory ChartDataDto.fromJson(Map<String, dynamic> json) {
    return ChartDataDto(
      x: json['x'] is List
          ? (json['x'] as List).map((e) => _string(e) ?? '').toList()
          : null,
      y: json['y'] is List
          ? (json['y'] as List)
              .map((e) => _double(e))
              .toList()
          : null,
      type: _string(json['type']),
      title: _string(json['title']),
    );
  }
}

// Image Data DTO
class ImageDataDto {
  const ImageDataDto({
    this.url,
    this.filename,
    this.base64,
    this.prompt,
  });

  final String? url;
  final String? filename;
  final String? base64;
  final String? prompt;

  factory ImageDataDto.fromJson(Map<String, dynamic> json) {
    return ImageDataDto(
      url: _string(json['url']),
      filename: _string(json['filename']),
      base64: _string(json['base64']),
      prompt: _string(json['prompt']),
    );
  }
}

// Search Result DTO
class SearchResultDto {
  const SearchResultDto({
    this.title,
    this.link,
    this.snippet,
  });

  final String? title;
  final String? link;
  final String? snippet;

  factory SearchResultDto.fromJson(Map<String, dynamic> json) {
    return SearchResultDto(
      title: _string(json['title']),
      link: _string(json['link']),
      snippet: _string(json['snippet']),
    );
  }
}

// Search Data DTO
class SearchDataDto {
  const SearchDataDto({
    this.success,
    this.query,
    this.results,
  });

  final bool? success;
  final String? query;
  final List<SearchResultDto>? results;

  factory SearchDataDto.fromJson(Map<String, dynamic> json) {
    return SearchDataDto(
      success: json['success'] != null ? _bool(json['success']) : null,
      query: _string(json['query']),
      results: json['results'] is List
          ? (json['results'] as List)
              .map((e) => SearchResultDto.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }
}

// Chat Message Response
class ChatMessageResponse {
  const ChatMessageResponse({
    required this.response,
    this.sessionId,
    this.timestamp,
    this.chart,
    this.image,
    this.search,
  });

  final String response;
  final String? sessionId;
  final String? timestamp;
  final ChartDataDto? chart;
  final ImageDataDto? image;
  final SearchDataDto? search;

  factory ChatMessageResponse.fromJson(Map<String, dynamic> json) {
    return ChatMessageResponse(
      response: _string(json['response']) ?? '',
      sessionId: _string(json['session_id']),
      timestamp: _string(json['timestamp']),
      chart: json['chart'] is Map<String, dynamic>
          ? ChartDataDto.fromJson(json['chart'] as Map<String, dynamic>)
          : null,
      image: json['image'] is Map<String, dynamic>
          ? ImageDataDto.fromJson(json['image'] as Map<String, dynamic>)
          : null,
      search: json['search'] is Map<String, dynamic>
          ? SearchDataDto.fromJson(json['search'] as Map<String, dynamic>)
          : null,
    );
  }
}

// Chat Session Info
class ChatSessionInfo {
  const ChatSessionInfo({
    required this.sessionId,
    this.title,
    this.timestamp,
  });

  final String sessionId;
  final String? title;
  final String? timestamp;

  factory ChatSessionInfo.fromJson(String key, Map<String, dynamic> json) {
    return ChatSessionInfo(
      sessionId: key,
      title: _string(json['title']),
      timestamp: _string(json['timestamp']),
    );
  }
}

// Chat History Response
class ChatHistoryResponse {
  const ChatHistoryResponse({
    required this.sessions,
  });

  final List<ChatSessionInfo> sessions;

  factory ChatHistoryResponse.fromJson(Map<String, dynamic> json) {
    final sessions = <ChatSessionInfo>[];
    json.forEach((key, value) {
      // Filter out empty or invalid session IDs (null as string)
      if (key.isNotEmpty &&
          key.toLowerCase() != 'null' &&
          value is Map<String, dynamic>) {
        sessions.add(ChatSessionInfo.fromJson(key, value));
      }
    });
    return ChatHistoryResponse(sessions: sessions);
  }
}

// Chat Session Message
class ChatSessionMessage {
  const ChatSessionMessage({
    required this.role,
    required this.content,
    this.chart,
    this.image,
  });

  final String role; // 'user' or 'assistant'
  final String content;
  final ChartDataDto? chart;
  final ImageDataDto? image;

  factory ChatSessionMessage.fromJson(Map<String, dynamic> json) {
    return ChatSessionMessage(
      role: _string(json['role']) ?? 'assistant',
      content: _string(json['content']) ?? '',
      chart: json['chart'] is Map<String, dynamic>
          ? ChartDataDto.fromJson(json['chart'] as Map<String, dynamic>)
          : null,
      image: json['image'] is Map<String, dynamic>
          ? ImageDataDto.fromJson(json['image'] as Map<String, dynamic>)
          : null,
    );
  }
}

// Chat Session Response
class ChatSessionResponse {
  const ChatSessionResponse({
    required this.messages,
    this.title,
    this.timestamp,
  });

  final List<ChatSessionMessage> messages;
  final String? title;
  final String? timestamp;

  factory ChatSessionResponse.fromJson(Map<String, dynamic> json) {
    return ChatSessionResponse(
      messages: json['messages'] is List
          ? (json['messages'] as List)
              .map((e) => ChatSessionMessage.fromJson(
                  e as Map<String, dynamic>))
              .toList()
          : [],
      title: _string(json['title']),
      timestamp: _string(json['timestamp']),
    );
  }
}

