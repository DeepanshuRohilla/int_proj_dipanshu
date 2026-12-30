import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/models/channel_model.dart';
import '../data/models/message_model.dart';
import '../data/models/user_model.dart';
import '../data/seed/mock_data.dart';
import 'auth_controller.dart';

/// Indicates whether the user is currently viewing a channel or a DM thread.
enum ConversationType { channel, dm }

/// Manages channels, 2-way DMs, unread counts, and search in memory via GetX.
class ChatController extends GetxController {
  final RxList<ChannelModel> channels = <ChannelModel>[].obs;
  final RxMap<String, List<MessageModel>> channelMessages =
      <String, List<MessageModel>>{}.obs;
  final RxMap<String, List<MessageModel>> dmMessages =
      <String, List<MessageModel>>{}.obs;
  final RxMap<String, int> dmUnreadCounts = <String, int>{}.obs;

  // Active selection state
  final Rx<ConversationType> activeType = ConversationType.channel.obs;
  final RxString activeId = ''.obs;

  // Bonus: message search state
  final RxBool isSearchOpen = false.obs;
  final RxString searchQuery = ''.obs;

  final ScrollController scrollController = ScrollController();

  AuthController get _auth => Get.find<AuthController>();

  @override
  void onInit() {
    super.onInit();
    channels.assignAll(MockData.channels);
    channelMessages.assignAll(MockData.buildChannelMessages());
    dmMessages.assignAll(MockData.buildDmMessages());
    dmUnreadCounts.assignAll(MockData.buildDmUnreadCounts());
    selectDefaultChannel();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  String _dmKey(String otherUserId) {
    final myId = _auth.currentUser.value?.id ?? '';
    return MockData.pairKey(myId, otherUserId);
  }

  // --- Computed getters ---

  /// Every registered user except the currently logged-in user.
  List<UserModel> get dmUsers {
    final myId = _auth.currentUser.value?.id;
    return _auth.credentials
        .map((c) => c.user)
        .where((u) => u.id != myId)
        .toList();
  }

  bool get isChannelActive => activeType.value == ConversationType.channel;

  ChannelModel? get activeChannel {
    if (!isChannelActive) return null;
    return channels.firstWhereOrNull((c) => c.id == activeId.value);
  }

  UserModel? get activeDmUser {
    if (isChannelActive) return null;
    return dmUsers.firstWhereOrNull((u) => u.id == activeId.value);
  }

  List<MessageModel> get activeMessages {
    final source = isChannelActive
        ? channelMessages[activeId.value]
        : dmMessages[_dmKey(activeId.value)];
    return source ?? const [];
  }

  /// Total unread count across all channels and the current user's DMs.
  int get totalUnreadCount {
    final channelUnread =
        channels.fold<int>(0, (sum, c) => sum + c.unreadCount);
    final dmUnread =
        dmUsers.fold<int>(0, (sum, u) => sum + unreadCountForDm(u.id));
    return channelUnread + dmUnread;
  }

  /// Number of messages in the active conversation matching [searchQuery].
  int get matchingMessageCount {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return 0;
    return activeMessages
        .where((m) => m.content.toLowerCase().contains(query))
        .length;
  }

  int unreadCountForDm(String userId) => dmUnreadCounts[_dmKey(userId)] ?? 0;

  // --- Selection & Unread Tracking ---

  /// Selects the first channel (used on startup and when switching accounts).
  void selectDefaultChannel() {
    if (channels.isEmpty) return;
    selectChannel(channels.first.id);
  }

  /// Opens a channel, clears its unread count, and resets active search.
  void selectChannel(String channelId) {
    activeType.value = ConversationType.channel;
    activeId.value = channelId;
    clearSearch();
    _markChannelAsRead(channelId);
    scrollToBottom(animated: false);
  }

  /// Opens a 2-way DM thread, clears its unread count, and resets search.
  void selectDm(String userId) {
    activeType.value = ConversationType.dm;
    activeId.value = userId;
    clearSearch();
    _markDmAsRead(userId);
    scrollToBottom(animated: false);
  }

  void _markChannelAsRead(String channelId) {
    final index = channels.indexWhere((c) => c.id == channelId);
    if (index == -1 || channels[index].unreadCount == 0) return;
    channels[index] = channels[index].copyWith(unreadCount: 0);
  }

  void _markDmAsRead(String userId) {
    final key = _dmKey(userId);
    if ((dmUnreadCounts[key] ?? 0) == 0) return;
    dmUnreadCounts[key] = 0;
  }

  // --- Messaging ---

  /// Appends a new message from the current user to the active in-memory thread.
  void sendMessage(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty || activeId.value.isEmpty) return;

    final user = _auth.currentUser.value;
    if (user == null) return;

    final key = isChannelActive ? activeId.value : _dmKey(activeId.value);
    final message = MessageModel(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      conversationId: key,
      senderId: user.id,
      senderName: user.name,
      senderColorValue: user.avatarColorValue,
      content: text,
      timestamp: DateTime.now(),
    );

    if (isChannelActive) {
      final list = List<MessageModel>.from(channelMessages[key] ?? const [])
        ..add(message);
      channelMessages[key] = list;
      channelMessages.refresh();
    } else {
      final list = List<MessageModel>.from(dmMessages[key] ?? const [])
        ..add(message);
      dmMessages[key] = list;
      dmMessages.refresh();
    }

    scrollToBottom(animated: true);
  }

  /// Adds a new channel to the in-memory list and immediately selects it.
  bool createChannel({
    required String name,
    String description = '',
  }) {
    final slug = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'[^a-z0-9\-_]'), '');
    if (slug.isEmpty || channels.any((c) => c.name == slug)) {
      return false;
    }

    final channel = ChannelModel(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      name: slug,
      description: description.trim().isEmpty
          ? 'Discussion for #$slug'
          : description.trim(),
      unreadCount: 0,
    );

    channels.add(channel);
    channelMessages[channel.id] = [];
    selectChannel(channel.id);
    return true;
  }

  // --- Search (Bonus Feature) ---

  void toggleSearch() {
    isSearchOpen.value = !isSearchOpen.value;
    if (!isSearchOpen.value) {
      searchQuery.value = '';
    }
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void clearSearch() {
    searchQuery.value = '';
    isSearchOpen.value = false;
  }

  // --- Scrolling ---

  void scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.positions.length != 1) return;
      final target = scrollController.position.maxScrollExtent;
      if (animated) {
        scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      } else {
        scrollController.jumpTo(target);
      }
    });
  }
}
