import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:weather_app/features/chat_bot/data/models/chat_message_model.dart';
import 'package:weather_app/features/chat_bot/presentation/views/widgets/chat_message_bubble.dart';

class ChatContainer extends StatelessWidget {
  const ChatContainer({
    super.key,
    required this.messages,
    required this.scrollController,
    this.isLoading = false,
  });

  final List<ChatMessageModel> messages;
  final ScrollController scrollController;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom == 0
            ? 78
            : MediaQuery.of(context).viewInsets.bottom + 64,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xff1C1B33).withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            child: messages.isEmpty
                ? Center(
                    child: Text(
                      'No messages yet',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 16,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return ChatMessageBubble(message: messages[index]);
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
