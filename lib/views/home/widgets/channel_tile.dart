import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../data/models/channel_model.dart';

/// Sidebar row representing a workspace channel with active highlight and unread badge.
class ChannelTile extends StatelessWidget {
  final ChannelModel channel;
  final bool isSelected;
  final VoidCallback onTap;

  const ChannelTile({
    super.key,
    required this.channel,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = channel.unreadCount > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
      child: Material(
        color: isSelected ? AppColors.activeChannel : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          hoverColor: AppColors.sidebarHover,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              children: [
                Icon(
                  channel.isPrivate ? Icons.lock_outline : Icons.tag,
                  size: 16,
                  color: isSelected || hasUnread
                      ? AppColors.sidebarTextBright
                      : AppColors.sidebarText,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    channel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected || hasUnread
                          ? AppColors.sidebarTextBright
                          : AppColors.sidebarText,
                      fontWeight: isSelected || hasUnread
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
                if (hasUnread)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.unreadBadge,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      channel.unreadCount > 99
                          ? '99+'
                          : '${channel.unreadCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
