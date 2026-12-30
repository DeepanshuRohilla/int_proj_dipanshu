import '../models/channel_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

/// Simple in-memory seed data shared across auth and chat.
class MockData {
  MockData._();

  /// Password for all seeded demo accounts.
  static const String demoPassword = '123456';

  /// All built-in workspace users. Every user here can log in and chat.
  static const List<UserModel> users = [
    UserModel(
      id: 'u_demo',
      name: 'Test User',
      email: 'testuser@gmail.com',
      title: 'Workspace Member',
      avatarColorValue: 0xFF1164A3,
      status: UserStatus.online,
    ),
    UserModel(
      id: 'u_maya',
      name: 'Maya Patel',
      email: 'maya@immverse.dev',
      title: 'Product Designer',
      avatarColorValue: 0xFF007A5A,
      status: UserStatus.online,
    ),
    UserModel(
      id: 'u_liam',
      name: 'Liam O\'Connor',
      email: 'liam@immverse.dev',
      title: 'Mobile Engineer',
      avatarColorValue: 0xFF1164A3,
      status: UserStatus.online,
    ),
    UserModel(
      id: 'u_sofia',
      name: 'Sofia Chen',
      email: 'sofia@immverse.dev',
      title: 'Engineering Manager',
      avatarColorValue: 0xFF6B4FBB,
      status: UserStatus.away,
    ),
    UserModel(
      id: 'u_noah',
      name: 'Noah Brooks',
      email: 'noah@immverse.dev',
      title: 'QA Lead',
      avatarColorValue: 0xFFD97706,
      status: UserStatus.offline,
    ),
  ];

  /// Default workspace channels shared by all users.
  static const List<ChannelModel> channels = [
    ChannelModel(
      id: 'c_general',
      name: 'general',
      description: 'Team-wide announcements and updates.',
    ),
    ChannelModel(
      id: 'c_engineering',
      name: 'engineering',
      description: 'Code, architecture, and build chats.',
      unreadCount: 2,
    ),
    ChannelModel(
      id: 'c_random',
      name: 'random',
      description: 'Casual chat and coffee breaks.',
    ),
  ];

  /// Order-independent key for a 2-way DM thread (A↔B == B↔A).
  static String pairKey(String userA, String userB) {
    final ids = [userA, userB]..sort();
    return ids.join('__');
  }

  /// Short starter messages for each channel.
  static Map<String, List<MessageModel>> buildChannelMessages() {
    final now = DateTime.now();
    return {
      'c_general': [
        MessageModel(
          id: 'm_gen_1',
          conversationId: 'c_general',
          senderId: 'u_sofia',
          senderName: 'Sofia Chen',
          senderColorValue: 0xFF6B4FBB,
          content: 'Welcome to Immverse Workspace! Feel free to jump in.',
          timestamp: now.subtract(const Duration(hours: 2)),
        ),
      ],
      'c_engineering': [
        MessageModel(
          id: 'm_eng_1',
          conversationId: 'c_engineering',
          senderId: 'u_liam',
          senderName: 'Liam O\'Connor',
          senderColorValue: 0xFF1164A3,
          content: 'State management is wired up with GetX controllers.',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 10)),
        ),
        MessageModel(
          id: 'm_eng_2',
          conversationId: 'c_engineering',
          senderId: 'u_noah',
          senderName: 'Noah Brooks',
          senderColorValue: 0xFFD97706,
          content: 'Looks clean! Unread badges clear when opening a channel.',
          timestamp: now.subtract(const Duration(minutes: 25)),
        ),
      ],
      'c_random': [
        MessageModel(
          id: 'm_ran_1',
          conversationId: 'c_random',
          senderId: 'u_maya',
          senderName: 'Maya Patel',
          senderColorValue: 0xFF007A5A,
          content: 'Anyone up for a coffee break?',
          timestamp: now.subtract(const Duration(days: 1)),
        ),
      ],
    };
  }

  /// Short starter 2-way DMs seeded for the demo account.
  static Map<String, List<MessageModel>> buildDmMessages() {
    final now = DateTime.now();
    final mayaKey = pairKey('u_demo', 'u_maya');
    final sofiaKey = pairKey('u_demo', 'u_sofia');

    return {
      mayaKey: [
        MessageModel(
          id: 'm_dm_1',
          conversationId: mayaKey,
          senderId: 'u_maya',
          senderName: 'Maya Patel',
          senderColorValue: 0xFF007A5A,
          content: 'Hey! Check out the new sidebar colors.',
          timestamp: now.subtract(const Duration(hours: 2)),
        ),
      ],
      sofiaKey: [
        MessageModel(
          id: 'm_dm_2',
          conversationId: sofiaKey,
          senderId: 'u_sofia',
          senderName: 'Sofia Chen',
          senderColorValue: 0xFF6B4FBB,
          content: 'Ping me when you are ready for the walkthrough.',
          timestamp: now.subtract(const Duration(days: 1)),
        ),
      ],
    };
  }

  /// Initial unread DM counts for the demo account.
  static Map<String, int> buildDmUnreadCounts() => {
    pairKey('u_demo', 'u_maya'): 1,
  };
}
