import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/chat_controller.dart';
import '../../../core/utils/date_formatter.dart';
import 'message_bubble.dart';

/// Scrollable list of messages with day separators and search highlighting.
class MessageList extends StatelessWidget {
  const MessageList({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = Get.find<ChatController>();
    final auth = Get.find<AuthController>();

    return Obx(() {
      final messages = chat.activeMessages;
      final query = chat.searchQuery.value;
      final currentUserId = auth.currentUser.value?.id;
      final isChannel = chat.isChannelActive;
      final channelName = chat.activeChannel?.name ?? 'channel';
      final dmName = chat.activeDmUser?.name ?? 'colleague';

      if (messages.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.aubergine.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isChannel ? Icons.tag_rounded : Icons.chat_bubble_outline,
                    size: 28,
                    color: AppColors.aubergine,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isChannel
                      ? 'Welcome to #$channelName!'
                      : 'Start a conversation with $dmName',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Send a message below to get things started.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return ListView.builder(
        controller: chat.scrollController,
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final message = messages[index];
          final showDivider = index == 0 ||
              !DateFormatter.isSameDay(
                messages[index - 1].timestamp,
                message.timestamp,
              );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDivider)
                _DayDivider(
                  label: DateFormatter.formatDayDivider(message.timestamp),
                ),
              MessageBubble(
                message: message,
                isOwnMessage: message.senderId == currentUserId,
                searchQuery: query,
              ),
            ],
          );
        },
      );
    });
  }
}

class _DayDivider extends StatelessWidget {
  final String label;

  const _DayDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Expanded(child: Divider(height: 1)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const Expanded(child: Divider(height: 1)),
        ],
      ),
    );
  }
}
