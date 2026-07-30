import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/ai_repository.dart';

final aiRepoProvider = Provider((ref) => AiRepository());

class ChatMessage {
  final String role;
  final String text;
  final DateTime timestamp;

  const ChatMessage({
    required this.role,
    required this.text,
    required this.timestamp,
  });

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
}

class AiChatNotifier extends AsyncNotifier<List<ChatMessage>> {
  @override
  Future<List<ChatMessage>> build() async {
    return [
      ChatMessage(
        role: 'assistant',
        text: '¡Hola! Soy Finia IA 🤖\n\nPuedo analizar tus gastos, darte consejos personalizados y responder preguntas sobre tus finanzas. ¿En qué te puedo ayudar hoy?',
        timestamp: DateTime.now(),
      ),
    ];
  }

  Future<void> sendMessage(String text) async {
    final current = state.valueOrNull ?? [];

    state = AsyncData([
      ...current,
      ChatMessage(role: 'user', text: text, timestamp: DateTime.now()),
    ]);

    state = AsyncLoading();

    try {
      final month = DateTime.now().toIso8601String().substring(0, 7);
      final result = await ref.read(aiRepoProvider).analyze(
            month: month,
            question: text,
          );
      final analysis = result['analysis']?.toString() ?? 'No pude obtener un análisis en este momento.';

      state = AsyncData([
        ...current,
        ChatMessage(role: 'user', text: text, timestamp: DateTime.now()),
        ChatMessage(role: 'assistant', text: analysis, timestamp: DateTime.now()),
      ]);
    } catch (e) {
      state = AsyncData([
        ...current,
        ChatMessage(role: 'user', text: text, timestamp: DateTime.now()),
        ChatMessage(
          role: 'assistant',
          text: 'Lo siento, no pude procesar tu consulta. Verifica tu conexión e intenta de nuevo.',
          timestamp: DateTime.now(),
        ),
      ]);
    }
  }
}

final aiChatProvider =
    AsyncNotifierProvider<AiChatNotifier, List<ChatMessage>>(AiChatNotifier.new);
