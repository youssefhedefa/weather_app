import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:logger/logger.dart';
import 'package:weather_app/features/chat_bot/data/models/chat_message_model.dart';
import 'package:weather_app/features/chat_bot/domain/repositories/chat_repository.dart';
import 'package:weather_app/features/chat_bot/presentation/cubit/chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository chatRepository;
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  ChatCubit({required this.chatRepository}) : super(const ChatState()) {
    _initializeChat();
  }

  void _initializeChat() {
    logger.d('🚀 Initializing chat...');
    final welcomeMessage = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: "Hello! 👋 I'm your weather assistant. I can help you with:\n\n"
          "• Understanding weather conditions ☁️\n"
          "• Weather forecasts 📊\n"
          "• Temperature information 🌡️\n"
          "• Weather-related questions ❓\n\n"
          "How can I assist you today?",
      isUser: false,
      timestamp: DateTime.now(),
    );

    emit(state.copyWith(
      status: ChatStatus.success,
      messages: [welcomeMessage],
    ));
    logger.i('✅ Chat initialized with welcome message');
  }

  Future<void> sendMessage(String messageText) async {
    if (messageText.trim().isEmpty) {
      logger.w('⚠️ Attempted to send empty message');
      return;
    }

    logger.d('📤 Cubit: Sending user message - $messageText');

    // Add user message
    final userMessage = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: messageText.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );

    final updatedMessages = [...state.messages, userMessage];
    emit(state.copyWith(
      status: ChatStatus.loading,
      messages: updatedMessages,
    ));

    // Add loading indicator message
    final loadingMessage = ChatMessageModel(
      id: '${DateTime.now().millisecondsSinceEpoch}_loading',
      text: '...',
      isUser: false,
      timestamp: DateTime.now(),
      isLoading: true,
    );

    emit(state.copyWith(
      messages: [...updatedMessages, loadingMessage],
    ));

    // Convert messages to Gemini Content format (excluding the loading message)
    final history = _convertToGeminiHistory(updatedMessages);

    // Send message to AI
    final result = await chatRepository.sendMessage(messageText, history);

    result.fold(
      (error) {
        logger.e('❌ Cubit: Error getting AI response - $error');

        // Remove loading message and add error message
        final messagesWithoutLoading = updatedMessages;
        final errorMessage = ChatMessageModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: "I apologize, but I'm having trouble connecting right now. Please try again in a moment. 😔",
          isUser: false,
          timestamp: DateTime.now(),
        );

        emit(state.copyWith(
          status: ChatStatus.error,
          messages: [...messagesWithoutLoading, errorMessage],
          errorMessage: error,
        ));
      },
      (response) {
        logger.i('✅ Cubit: AI response received');
        logger.d('📝 Response: $response');

        // Remove loading message and add AI response
        final messagesWithoutLoading = updatedMessages;
        final aiMessage = ChatMessageModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: response,
          isUser: false,
          timestamp: DateTime.now(),
        );

        emit(state.copyWith(
          status: ChatStatus.success,
          messages: [...messagesWithoutLoading, aiMessage],
        ));
      },
    );
  }

  List<Content> _convertToGeminiHistory(List<ChatMessageModel> messages) {
    final history = <Content>[];

    for (final message in messages) {
      if (!message.isLoading) {
        history.add(Content(
          message.isUser ? 'user' : 'model',
          [TextPart(message.text)],
        ));
      }
    }

    return history;
  }

  void clearChat() {
    logger.d('🗑️ Clearing chat history');
    _initializeChat();
  }
}

