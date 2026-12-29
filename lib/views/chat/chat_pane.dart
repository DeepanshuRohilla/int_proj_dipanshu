import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import 'widgets/chat_header.dart';
import 'widgets/message_input.dart';
import 'widgets/message_list.dart';
import 'widgets/message_search_bar.dart';

/// Main messaging area combining header, search bar, message list, and composer.
class ChatPane extends StatelessWidget {
  final bool showMenuButton;
  final VoidCallback? onMenuPressed;

  const ChatPane({
    super.key,
    this.showMenuButton = false,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        children: [
          ChatHeader(
            showMenuButton: showMenuButton,
            onMenuPressed: onMenuPressed,
          ),
          const MessageSearchBar(),
          const Expanded(child: MessageList()),
          const MessageInput(),
        ],
      ),
    );
  }
}
