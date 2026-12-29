import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../controllers/chat_controller.dart';

/// Bonus feature: inline keyword search bar that highlights matching messages.
class MessageSearchBar extends StatefulWidget {
  const MessageSearchBar({super.key});

  @override
  State<MessageSearchBar> createState() => _MessageSearchBarState();
}

class _MessageSearchBarState extends State<MessageSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chat = Get.find<ChatController>();

    return Obx(() {
      if (!chat.isSearchOpen.value) return const SizedBox.shrink();

      final query = chat.searchQuery.value;
      final matchCount = chat.matchingMessageCount;

      if (query.isEmpty && _controller.text.isNotEmpty) {
        _controller.clear();
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: const BoxDecoration(
          color: AppColors.surfaceSubtle,
          border: Border(
            bottom: BorderSide(color: AppColors.border),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: chat.updateSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search messages in this conversation...',
                  isDense: true,
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _controller.clear();
                            chat.updateSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
            ),
            if (query.trim().isNotEmpty) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: matchCount > 0
                      ? AppColors.searchHighlight
                      : AppColors.border,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  matchCount == 1 ? '1 match' : '$matchCount matches',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 4),
            TextButton(
              onPressed: () {
                _controller.clear();
                chat.clearSearch();
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    });
  }
}
