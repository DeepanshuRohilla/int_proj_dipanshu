import 'package:flutter/material.dart';

import '../data/models/channel_model.dart';
import '../data/models/message_model.dart';
import '../data/models/user_model.dart';
import '../data/seed/mock_data.dart';
import 'auth_provider.dart';

/// Indicates whether the user is currently viewing a channel or a DM thread.
enum ConversationType { channel, dm }

/// Manages channels, messages per channel, 2-way DMs, unread counts, and search.
class ChatProvider extends ChangeNotifier {
  final AuthProvider _auth;

  // In-memory state
  final List<ChannelModel> channels = List<ChannelModel>.from(MockData.channels);
  final Map<String, List<MessageModel>> channelMessages =
      MockData.buildChannelMessages();
  final Map<String, List<MessageModel>> dmMessages = MockData.buildDmMessages();
  final Map<String, int> dmUnreadCounts = MockData.buildDmUnreadCounts();

  // Active selection state
  ConversationType activeType = ConversationType.channel;
  String activeId = '';

  // Bonus: message search state
  bool isSearchOpen = false;
  String searchQuery = '';

  final ScrollController scrollController = ScrollController();

  String? _lastUserId;

  ChatProvider(this._auth) {
    _lastUserId = _auth.currentUser?.id;
    _auth.addListener(_onAuthChanged);
    selectDefaultChannel(notify: false);
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    scrollController.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    final currentId = _auth.currentUser?.id;
    if (currentId != _lastUserId) {
      _lastUserId = currentId;
      selectDefaultChannel(notify: false);
    }
    notifyListeners();
  }

  String _dmKey(String otherUserId) {
    final myId = _auth.currentUser?.id ?? '';
    return MockData.pairKey(myId, otherUserId);
  }

  // --- Computed getters ---

  /// Every registered user except the currently logged-in user.
  List<UserModel> get dmUsers {
    final myId = _auth.currentUser?.id;
    return _auth.credentials
        .map((c) => c.user)
        .where((u) => u.id != myId)
        .toList();
  }

  bool get isChannelActive => activeType == ConversationType.channel;

  ChannelModel? get activeChannel {
    if (!isChannelActive) return null;
    for (final channel in channels) {
      if (channel.id == activeId) return channel;
    }
    return null;
  }

  UserModel? get activeDmUser {
    if (isChannelActive) return null;
    for (final user in dmUsers) {
      if (user.id == activeId) return user;
    }
    return null;
  }

  List<MessageModel> get activeMessages {
    final source = isChannelActive
        ? channelMessages[activeId]
        : dmMessages[_dmKey(activeId)];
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
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return 0;
    return activeMessages
        .where((m) => m.content.toLowerCase().contains(query))
        .length;
  }

  int unreadCountForDm(String userId) => dmUnreadCounts[_dmKey(userId)] ?? 0;

  // --- Selection & Unread Tracking ---

  /// Selects the first channel (used on startup and when switching accounts).
  void selectDefaultChannel({bool notify = true}) {
    if (channels.isEmpty) return;
    activeType = ConversationType.channel;
    activeId = channels.first.id;
    searchQuery = '';
    isSearchOpen = false;
    _markChannelAsRead(channels.first.id);
    if (notify) notifyListeners();
    scrollToBottom(animated: false);
  }

  /// Opens a channel, clears its unread count, and resets active search.
  void selectChannel(String channelId) {
    activeType = ConversationType.channel;
    activeId = channelId;
    searchQuery = '';
    isSearchOpen = false;
    _markChannelAsRead(channelId);
    notifyListeners();
    scrollToBottom(animated: false);
  }

  /// Opens a 2-way DM thread, clears its unread count, and resets search.
  void selectDm(String userId) {
    activeType = ConversationType.dm;
    activeId = userId;
    searchQuery = '';
    isSearchOpen = false;
    _markDmAsRead(userId);
    notifyListeners();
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
    if (text.isEmpty || activeId.isEmpty) return;

    final user = _auth.currentUser;
    if (user == null) return;

    final key = isChannelActive ? activeId : _dmKey(activeId);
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
      channelMessages.putIfAbsent(key, () => []).add(message);
    } else {
      dmMessages.putIfAbsent(key, () => []).add(message);
    }

    notifyListeners();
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
    isSearchOpen = !isSearchOpen;
    if (!isSearchOpen) {
      searchQuery = '';
    }
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    searchQuery = '';
    isSearchOpen = false;
    notifyListeners();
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
