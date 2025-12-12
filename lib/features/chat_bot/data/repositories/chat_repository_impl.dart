import 'package:dartz/dartz.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:logger/logger.dart';
import 'package:weather_app/features/chat_bot/data/datasources/chat_remote_datasource.dart';
import 'package:weather_app/features/chat_bot/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource chatRemoteDataSource;
  final Logger logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 3,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  ChatRepositoryImpl({required this.chatRemoteDataSource});

  @override
  Future<Either<String, String>> sendMessage(
      String message, List<Content> history) async {
    logger.d('🔄 Repository: Sending message...');
    try {
      final response = await chatRemoteDataSource.sendMessage(message, history);
      logger.i('✅ Repository: Message sent successfully');
      return Right(response);
    } catch (e) {
      logger.e('❌ Repository: Failed to send message', error: e);
      return Left(e.toString());
    }
  }
}
