import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/di/dependency_injection.dart';
import 'package:weather_app/features/chat_bot/presentation/cubit/chat_cubit.dart';
import 'package:weather_app/features/chat_bot/presentation/cubit/chat_state.dart';
import 'package:weather_app/features/chat_bot/presentation/views/widgets/chat_app_bar.dart';
import 'package:weather_app/features/chat_bot/presentation/views/widgets/chat_container.dart';
import 'package:weather_app/features/chat_bot/presentation/views/widgets/chat_input_area.dart';
import 'package:weather_app/features/home/presentation/views/widgets/scaffold_with_background.dart';

class ChatBotView extends StatelessWidget {
  const ChatBotView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ChatCubit>(),
      child: const ChatBotViewContent(),
    );
  }
}

class ChatBotViewContent extends StatefulWidget {
  const ChatBotViewContent({super.key});

  @override
  State<ChatBotViewContent> createState() => _ChatBotViewContentState();
}

class _ChatBotViewContentState extends State<ChatBotViewContent> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final message = _messageController.text.trim();
    context.read<ChatCubit>().sendMessage(message);
    _messageController.clear();

    // Scroll to bottom after a short delay to allow the message to be added
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldWithBackground(
      bottomSheet: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom == 0
              ? 16
              : MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 8,
        ),
        child: ChatInputArea(
          messageController: _messageController,
          onSendMessage: _sendMessage,
        ),
      ),
      body: BlocListener<ChatCubit, ChatState>(
        listener: (context, state) {
          // Scroll to bottom when new messages arrive
          if (state.messages.isNotEmpty) {
            Future.delayed(const Duration(milliseconds: 300), _scrollToBottom);
          }
        },
        child: Column(
          children: [
            const SizedBox(height: 12),
            ChatAppBar(
              onClearChat: () {
                context.read<ChatCubit>().clearChat();
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<ChatCubit, ChatState>(
                builder: (context, state) {
                  return ChatContainer(
                    messages: state.messages,
                    scrollController: _scrollController,
                    isLoading: state.status == ChatStatus.loading,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
