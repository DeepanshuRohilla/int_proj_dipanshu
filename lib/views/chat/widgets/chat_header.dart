import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../controllers/chat_controller.dart';
import '../../../data/models/user_model.dart';

/// Top bar of the active chat pane displaying channel/DM details and search toggle.
class ChatHeader extends StatelessWidget {
  final bool showMenuButton;
  final VoidCallback? onMenuPressed;

  const ChatHeader({
    super.key,
    this.showMenuButton = false,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    final chat = Get.find<ChatController>();

    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Obx(() {
        final isChannel = chat.isChannelActive;
        final channel = chat.activeChannel;
        final dmUser = chat.activeDmUser;
        final totalUnread = chat.totalUnreadCount;

        final title = isChannel
            ? (channel?.name ?? 'channel')
            : (dmUser?.name ?? 'Direct Message');

        final subtitle = isChannel
            ? (channel?.description ?? '')
            : (dmUser != null
                ? '${dmUser.title} • ${_statusLabel(dmUser.status)}'
                : '');

        return Row(
          children: [
            if (showMenuButton)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      tooltip: 'Open channels & DMs',
                      icon: const Icon(Icons.menu_rounded),
                      onPressed: onMenuPressed,
                    ),
                    if (totalUnread > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.unreadBadge,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            totalUnread > 99 ? '99+' : '$totalUnread',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            if (isChannel)
              Icon(
                channel?.isPrivate == true ? Icons.lock_outline : Icons.tag,
                size: 20,
                color: AppColors.textPrimary,
              )
            else if (dmUser != null)
              _DmHeaderAvatar(user: dmUser),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Search messages',
              icon: Icon(
                chat.isSearchOpen.value
                    ? Icons.search_off_rounded
                    : Icons.search_rounded,
                color: chat.isSearchOpen.value
                    ? AppColors.activeChannel
                    : AppColors.textSecondary,
              ),
              onPressed: chat.toggleSearch,
            ),
          ],
        );
      }),
    );
  }

  String _statusLabel(UserStatus status) => switch (status) {
        UserStatus.online => 'Active',
        UserStatus.away => 'Away',
        UserStatus.offline => 'Offline',
      };
}

class _DmHeaderAvatar extends StatelessWidget {
  final UserModel user;

  const _DmHeaderAvatar({required this.user});

  Color get _statusColor => switch (user.status) {
        UserStatus.online => AppColors.onlineGreen,
        UserStatus.away => AppColors.awayAmber,
        UserStatus.offline => AppColors.offlineGrey,
      };

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Color(user.avatarColorValue),
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(
            user.initials,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _statusColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
