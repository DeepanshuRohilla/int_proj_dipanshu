import '../models/channel_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

/// Initial seeded workspace data used on first launch when no local data exists.
class MockData {
  MockData._();

  static const List<UserModel> dmUsers = [
    UserModel(
      id: 'u_maya',
      name: 'Maya Patel',
      email: 'maya.patel@acme.dev',
      title: 'Product Designer',
      avatarColorValue: 0xFF007A5A,
      status: UserStatus.online,
    ),
    UserModel(
      id: 'u_liam',
      name: 'Liam O\'Connor',
      email: 'liam.oconnor@acme.dev',
      title: 'Mobile Engineer',
      avatarColorValue: 0xFF1164A3,
      status: UserStatus.online,
    ),
    UserModel(
      id: 'u_sofia',
      name: 'Sofia Chen',
      email: 'sofia.chen@acme.dev',
      title: 'Engineering Manager',
      avatarColorValue: 0xFF6B4FBB,
      status: UserStatus.away,
    ),
    UserModel(
      id: 'u_noah',
      name: 'Noah Brooks',
      email: 'noah.brooks@acme.dev',
      title: 'QA Lead',
      avatarColorValue: 0xFFD97706,
      status: UserStatus.offline,
    ),
  ];

  static const List<ChannelModel> channels = [
    ChannelModel(
      id: 'c_general',
      name: 'general',
      description: 'Company-wide announcements and work-based matters.',
      unreadCount: 0,
    ),
    ChannelModel(
      id: 'c_engineering',
      name: 'engineering',
      description: 'Architecture, Flutter builds, and sprint discussions.',
      unreadCount: 3,
    ),
    ChannelModel(
      id: 'c_design',
      name: 'design-reviews',
      description: 'Share mockups, prototypes, and UI polish feedback.',
      unreadCount: 2,
    ),
    ChannelModel(
      id: 'c_releases',
      name: 'releases',
      description: 'Release checklists and APK deployment updates.',
      unreadCount: 1,
      isPrivate: true,
    ),
    ChannelModel(
      id: 'c_random',
      name: 'random',
      description: 'Non-work banter and team coffee chats.',
      unreadCount: 0,
    ),
  ];

  static Map<String, List<MessageModel>> buildChannelMessages() {
    final now = DateTime.now();
    DateTime ago({int days = 0, int hours = 0, int minutes = 0}) => now
        .subtract(Duration(days: days, hours: hours, minutes: minutes));

    return {
      'c_general': [
        MessageModel(
          id: 'm_gen_1',
          conversationId: 'c_general',
          senderId: 'u_sofia',
          senderName: 'Sofia Chen',
          senderColorValue: 0xFF6B4FBB,
          content:
              'Good morning team! Welcome to Acme Workspace. Please check #engineering for this sprint\'s priorities.',
          timestamp: ago(days: 1, hours: 3),
        ),
        MessageModel(
          id: 'm_gen_2',
          conversationId: 'c_general',
          senderId: 'u_maya',
          senderName: 'Maya Patel',
          senderColorValue: 0xFF007A5A,
          content:
              'Morning! Updated the SlackLite brand colors and icon spacing in Figma.',
          timestamp: ago(days: 1, hours: 2, minutes: 40),
        ),
        MessageModel(
          id: 'm_gen_3',
          conversationId: 'c_general',
          senderId: 'u_liam',
          senderName: 'Liam O\'Connor',
          senderColorValue: 0xFF1164A3,
          content:
              'Nice work Maya! We\'re demoing the Flutter chat UI build at 4 PM today.',
          timestamp: ago(hours: 1, minutes: 20),
        ),
      ],
      'c_engineering': [
        MessageModel(
          id: 'm_eng_1',
          conversationId: 'c_engineering',
          senderId: 'u_liam',
          senderName: 'Liam O\'Connor',
          senderColorValue: 0xFF1164A3,
          content:
              'Migrated the app state to GetX controllers with clean bindings and separated services.',
          timestamp: ago(hours: 4, minutes: 10),
        ),
        MessageModel(
          id: 'm_eng_2',
          conversationId: 'c_engineering',
          senderId: 'u_noah',
          senderName: 'Noah Brooks',
          senderColorValue: 0xFFD97706,
          content:
              'Tested unread badges on mobile and tablet widths—they clear immediately when opening a channel.',
          timestamp: ago(hours: 2, minutes: 15),
        ),
        MessageModel(
          id: 'm_eng_3',
          conversationId: 'c_engineering',
          senderId: 'u_sofia',
          senderName: 'Sofia Chen',
          senderColorValue: 0xFF6B4FBB,
          content:
              'Can someone also verify message search highlighting for case-insensitive keywords?',
          timestamp: ago(minutes: 42),
        ),
        MessageModel(
          id: 'm_eng_4',
          conversationId: 'c_engineering',
          senderId: 'u_liam',
          senderName: 'Liam O\'Connor',
          senderColorValue: 0xFF1164A3,
          content:
              'Yep, `HighlightedText` handles case-insensitive keyword matching and displays the match count.',
          timestamp: ago(minutes: 18),
        ),
      ],
      'c_design': [
        MessageModel(
          id: 'm_des_1',
          conversationId: 'c_design',
          senderId: 'u_maya',
          senderName: 'Maya Patel',
          senderColorValue: 0xFF007A5A,
          content:
              'Uploaded the responsive sidebar layout. On screens wider than 768px it stays pinned on the left.',
          timestamp: ago(hours: 3, minutes: 5),
        ),
        MessageModel(
          id: 'm_des_2',
          conversationId: 'c_design',
          senderId: 'u_sofia',
          senderName: 'Sofia Chen',
          senderColorValue: 0xFF6B4FBB,
          content:
              'Love the aubergine sidebar paired with the crisp white message canvas. Feels very familiar!',
          timestamp: ago(hours: 1, minutes: 50),
        ),
      ],
      'c_releases': [
        MessageModel(
          id: 'm_rel_1',
          conversationId: 'c_releases',
          senderId: 'u_noah',
          senderName: 'Noah Brooks',
          senderColorValue: 0xFFD97706,
          content:
              'QA sign-off checklist is green. Ready to build the release APK after the final code review.',
          timestamp: ago(hours: 5),
        ),
      ],
      'c_random': [
        MessageModel(
          id: 'm_ran_1',
          conversationId: 'c_random',
          senderId: 'u_maya',
          senderName: 'Maya Patel',
          senderColorValue: 0xFF007A5A,
          content: 'Coffee run in 10 minutes—drop your order here ☕',
          timestamp: ago(days: 1, hours: 5),
        ),
        MessageModel(
          id: 'm_ran_2',
          conversationId: 'c_random',
          senderId: 'u_liam',
          senderName: 'Liam O\'Connor',
          senderColorValue: 0xFF1164A3,
          content: 'Iced oat latte please! You\'re the best.',
          timestamp: ago(days: 1, hours: 4, minutes: 52),
        ),
      ],
    };
  }

  static Map<String, List<MessageModel>> buildDmMessages() {
    final now = DateTime.now();
    DateTime ago({int days = 0, int hours = 0, int minutes = 0}) => now
        .subtract(Duration(days: days, hours: hours, minutes: minutes));

    return {
      'u_maya': [
        MessageModel(
          id: 'm_dm_maya_1',
          conversationId: 'u_maya',
          senderId: 'u_maya',
          senderName: 'Maya Patel',
          senderColorValue: 0xFF007A5A,
          content:
              'Hey! Let me know if the unread badge contrast looks good on dark aubergine.',
          timestamp: ago(hours: 2, minutes: 30),
        ),
      ],
      'u_liam': [
        MessageModel(
          id: 'm_dm_liam_1',
          conversationId: 'u_liam',
          senderId: 'u_liam',
          senderName: 'Liam O\'Connor',
          senderColorValue: 0xFF1164A3,
          content:
              'Do we want local persistence via SharedPreferences for newly created channels too?',
          timestamp: ago(hours: 1, minutes: 5),
        ),
      ],
      'u_sofia': [
        MessageModel(
          id: 'm_dm_sofia_1',
          conversationId: 'u_sofia',
          senderId: 'u_sofia',
          senderName: 'Sofia Chen',
          senderColorValue: 0xFF6B4FBB,
          content:
              'Great progress this week! Ping me once you\'re ready for the walkthrough.',
          timestamp: ago(days: 1, hours: 1),
        ),
      ],
      'u_noah': [],
    };
  }

  static Map<String, int> buildDmUnreadCounts() => {
        'u_maya': 1,
        'u_liam': 1,
        'u_sofia': 0,
        'u_noah': 0,
      };
}
