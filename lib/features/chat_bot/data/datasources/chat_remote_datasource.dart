// import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:logger/logger.dart';
import 'package:weather_app/core/utilities/app_strings.dart';
import 'package:firebase_ai/firebase_ai.dart';

abstract class ChatRemoteDataSource {
  Future<String> sendMessage(String message, List<Content> history);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  late final GenerativeModel _model;

  ChatRemoteDataSourceImpl() {
    logger.d('🤖 Initializing Google Gemini AI...');
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.5-flash',
      systemInstruction: Content.system(
        'You are a helpful weather assistant with access to current weather data. '
        'Your primary purpose is to help users understand weather information, provide forecasts, '
        'and answer weather-related questions using the most up-to-date information available. '
        'Always provide current and accurate weather data when answering questions. '
        'Keep your responses concise, friendly, and informative. '
        'Use appropriate weather emojis when relevant (☀️ 🌤️ ⛅ 🌥️ ☁️ 🌦️ 🌧️ ⛈️ 🌩️ 🌨️ ❄️ 🌡️ 💨 🌬️). '
        'If asked about non-weather topics, politely redirect the conversation to weather. '
        'Today\'s date is December 12, 2025. Use current, real-time weather information in your responses.',
      ),
    );
    logger.i('✅ Google Gemini AI initialized successfully');
  }

  @override
  Future<String> sendMessage(String message, List<Content> history) async {
    logger.d('💬 Sending message to Gemini AI: $message');
    logger.d('📚 Chat history length: ${history.length}');

    try {
      // Create a chat session with history
      final chat = _model.startChat(history: history);

      // Send message and get response
      final response = await chat.sendMessage(Content.text(message));

      if (response.text != null && response.text!.isNotEmpty) {
        logger.i('✅ Gemini AI response received successfully');
        logger.d('📝 Response: ${response.text}');
        return response.text!;
      } else {
        logger.w('⚠️ Empty response from Gemini AI');
        return "I apologize, but I couldn't generate a response. Please try again.";
      }
    } catch (e) {
      final errorMessage = e.toString();
      logger.e('❌ Error sending message to Gemini AI', error: e);

      // Handle specific errors with user-friendly messages
      if (errorMessage.contains('API_KEY_INVALID') ||
          errorMessage.contains('invalid')) {
        throw Exception(
          'Invalid API key. Please check your Gemini API key at '
          'https://aistudio.google.com/apikey',
        );
      } else if (errorMessage.contains('quota') ||
          errorMessage.contains('429')) {
        throw Exception(
          'API quota exceeded. Please wait a moment and try again.',
        );
      } else if (errorMessage.contains('timeout')) {
        throw Exception(
          'Request timed out. Please check your internet connection.',
        );
      }

      throw Exception('Failed to get AI response: $e');
    }
  }
}
