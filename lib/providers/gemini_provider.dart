import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/gemini_service.dart';

final geminiServiceProvider = Provider<GeminiService>((ref) => GeminiService());

// ── Chat Message ───────────────────────────────────────
class ChatMessage {
  const ChatMessage({
    required this.content,
    required this.isUser,
    required this.timestamp,
  });

  final String content;
  final bool isUser;
  final DateTime timestamp;
}

// ── Chat Notifier ──────────────────────────────────────
class GeminiChatNotifier extends StateNotifier<AsyncValue<List<ChatMessage>>> {
  GeminiChatNotifier(this._geminiService)
      : super(const AsyncValue.data([]));

  final GeminiService _geminiService;

  Future<void> sendMessage(String message) async {
    final currentMessages = state.value ?? [];

    // Append user message immediately
    state = AsyncValue.data([
      ...currentMessages,
      ChatMessage(
        content:   message,
        isUser:    true,
        timestamp: DateTime.now(),
      ),
    ]);

    // Build history for context
    final history = currentMessages.map((m) => {
      'role':    m.isUser ? 'user' : 'model',
      'content': m.content,
    }).toList();

    try {
      final reply = await _geminiService.chat(message, history: history);
      state = AsyncValue.data([
        ...state.value!,
        ChatMessage(
          content:   reply,
          isUser:    false,
          timestamp: DateTime.now(),
        ),
      ]);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  void clearChat() => state = const AsyncValue.data([]);
}

final geminiChatProvider =
    StateNotifierProvider<GeminiChatNotifier, AsyncValue<List<ChatMessage>>>((ref) {
  return GeminiChatNotifier(ref.watch(geminiServiceProvider));
});
