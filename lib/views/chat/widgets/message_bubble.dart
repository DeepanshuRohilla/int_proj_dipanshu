import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/message_model.dart';
import 'highlighted_text.dart';

/// Displays a single Slack-style chat message with avatar, sender, timestamp, and content.
class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isOwnMessage;
  final String searchQuery;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isOwnMessage,
    this.searchQuery = '',
  });

  @override
  Widget build(BuildContext context) {
    final trimmedQuery = searchQuery.trim();
    final isMatch = trimmedQuery.isNotEmpty &&
        message.content.toLowerCase().contains(trimmedQuery.toLowerCase());

    final backgroundColor = isMatch
        ? AppColors.searchHighlight.withValues(alpha: 0.18)
        : (isOwnMessage ? AppColors.ownMessageBg : Colors.transparent);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: backgroundColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Color(message.senderColorValue),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              message.senderInitials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        isOwnMessage
                            ? '${message.senderName} (you)'
                            : message.senderName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormatter.formatTime(message.timestamp),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                HighlightedText(
                  text: message.content,
                  query: searchQuery,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.4,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
