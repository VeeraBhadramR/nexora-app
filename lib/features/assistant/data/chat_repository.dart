import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;

  ChatMessage({required this.text, required this.isUser, required this.time});
}

class ChatRepository {
  final Dio _dio;
  ChatRepository(this._dio);

  Future<String> sendMessage(String message, String? conversationId) async {
    final response = await _dio.post(
      ApiEndpoints.aiTextQuery,
      data: {
        'message': message,
        if (conversationId != null) 'conversation_id': conversationId,
      },
    );
    return response.data['reply'] as String;
  }
}

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.read(dioClientProvider)),
);
