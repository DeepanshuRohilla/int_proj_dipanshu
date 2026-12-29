import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/chat_controller.dart';
import '../../../core/constants/app_constants.dart';
import 'channel_tile.dart';
import 'create_channel_dialog.dart';
import 'dm_user_tile.dart';

/// Dark Slack-inspired workspace navigation sidebar showing channels, DMs, and user info.
class WorkspaceSidebar extends StatelessWidget {
  final VoidCallback? onConversationSelected;

  const WorkspaceSidebar({
    super.key,
    this.onConversationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final chat = Get.find<ChatController>();
    final auth = Get.find<AuthController>();

    return Container(
      width: AppConstants.sidebarWidth,
      color: AppColors.aubergine,
      child: SafeArea(
        child: Column(
          children: [
            // Workspace Header
            Container(
              height: 58,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                color: AppColors.aubergineDark,
                border: Border(
                  bottom: BorderSide(color: AppColors.sidebarDivider),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppConstants.workspaceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Obx(() {
                    final total = chat.totalUnreadCount;
                    if (total == 0) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.unreadBadge,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$total unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            // Scrollable Channels & Direct Messages list
            Expanded(
              child: Obx(() {
                final isChannelActive = chat.isChannelActive;
                final activeId = chat.activeId.value;
                final channels = chat.channels;
                final dmUsers = chat.dmUsers;

                return ListView(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  children: [
                    _SectionHeader(
                      label: 'Channels',
                      trailing: IconButton(
                        tooltip: 'Create channel',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        icon: const Icon(
                          Icons.add_box_outlined,
                          size: 18,
                          color: AppColors.sidebarText,
                        ),
                        onPressed: () async {
                          final created = await showDialog<bool>(
                            context: context,
                            builder: (_) => const CreateChannelDialog(),
                          );
                          if (created == true) {
                            onConversationSelected?.call();
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 2),
                    ...channels.map(
                      (channel) => ChannelTile(
                        channel: channel,
                        isSelected: isChannelActive && activeId == channel.id,
                        onTap: () {
                          chat.selectChannel(channel.id);
                          onConversationSelected?.call();
                        },
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Divider(
                        height: 1,
                        color: AppColors.sidebarDivider,
                      ),
                    ),
                    const _SectionHeader(label: 'Direct Messages'),
                    const SizedBox(height: 2),
                    ...dmUsers.map(
                      (user) => DmUserTile(
                        user: user,
                        isSelected: !isChannelActive && activeId == user.id,
                        unreadCount: chat.unreadCountForDm(user.id),
                        onTap: () {
                          chat.selectDm(user.id);
                          onConversationSelected?.call();
                        },
                      ),
                    ),
                  ],
                );
              }),
            ),

            // Current User Footer with Logout
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.aubergineDark,
                border: Border(
                  top: BorderSide(color: AppColors.sidebarDivider),
                ),
              ),
              child: Obx(() {
                final user = auth.currentUser.value;
                if (user == null) return const SizedBox.shrink();

                return Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Color(user.avatarColorValue),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            user.initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              color: AppColors.onlineGreen,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.aubergineDark,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            user.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.sidebarText,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sign out',
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.sidebarText,
                        size: 20,
                      ),
                      onPressed: auth.logout,
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final Widget? trailing;

  const _SectionHeader({
    required this.label,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 10, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.sidebarText,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
