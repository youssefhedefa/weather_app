import 'package:dartz/dartz.dart';
import 'package:firebase_ai/firebase_ai.dart';

abstract class ChatRepository {
  Future<Either<String, String>> sendMessage(String message, List<Content> history);
}

