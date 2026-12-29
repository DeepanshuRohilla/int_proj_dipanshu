# SlackLite — Flutter Chat UI Assignment

A clean, modern, Slack-inspired messaging frontend built with **Flutter** and **GetX** state management.

## Features Implemented

1. **Login / Signup UI**
   - Simulated authentication stored in memory (no backend or database required).
   - Switch smoothly between Sign In and Create Account modes.
   - Real-time input validation for email/username, display name, and password with clear inline error messages.
   - One-tap **Fill Demo Credentials** helper for quick testing.
   - Sign-out action in the workspace sidebar footer.

2. **Channel List**
   - Lists public and private workspace channels (`#general`, `#engineering`, `#design-reviews`, `#releases`, `#random`).
   - Clearly highlights the currently active channel.
   - Displays real-time **unread message count** badges.
   - Supports creating new public or private channels via a modal dialog.

3. **Messages Screen**
   - Displays sender avatar, sender name, timestamp, day dividers (`Today`, `Yesterday`, etc.), and message content.
   - Scrollable message list anchored at the latest messages at the bottom, with automatic scroll when switching channels or sending a message.
   - Input composer to send new messages stored in memory.

4. **Direct Messages (DMs)**
   - Lists available workspace members with online/away/offline presence indicators and unread badges.
   - Clicking any user opens their one-on-one DM thread.
   - Supports sending DM messages in memory.

## State Management & Data Storage

This project uses **GetX** (`get: ^4.7.3`) for state management, dependency injection, and routing, paired with simple **in-memory lists and maps** (initialized from `MockData`):

- `AuthController` manages the active user session, login/signup/logout flows, and an in-memory map of registered accounts.
- `ChatController` manages reactive in-memory collections for `channels`, `dmUsers`, `channelMessages`, `dmMessages`, and `dmUnreadCounts`, plus active selection and search state.
- `AppBinding` registers both controllers globally as permanent dependencies.

## Bonus Features Implemented

- **Message Search with Highlighting**: Toggle the search icon in the chat header to highlight matching keywords across messages in the active channel or DM thread (case-insensitive) with a live match counter.
- **Real-time Unread Badge Indicators**: Unread counts appear on individual channels, DM contacts, the workspace header, and the mobile drawer button, clearing immediately when a conversation is opened.
- **Responsive Layout**: Pinned dark aubergine sidebar on tablet/desktop widths (`>= 768px`) and a slide-out navigation drawer on mobile widths.

## Project Structure

```text
lib/
├── main.dart
├── app/
│   ├── bindings/app_binding.dart
│   ├── routes/
│   │   ├── app_pages.dart
│   │   └── app_routes.dart
│   └── theme/app_theme.dart
├── core/
│   ├── constants/app_constants.dart
│   └── utils/
│       ├── date_formatter.dart
│       └── validators.dart
├── data/
│   ├── models/
│   │   ├── channel_model.dart
│   │   ├── message_model.dart
│   │   └── user_model.dart
│   └── seed/mock_data.dart
├── controllers/
│   ├── auth_controller.dart
│   └── chat_controller.dart
└── views/
    ├── auth/
    │   ├── auth_screen.dart
    │   └── widgets/auth_text_field.dart
    ├── home/
    │   ├── home_screen.dart
    │   └── widgets/
    │       ├── channel_tile.dart
    │       ├── create_channel_dialog.dart
    │       ├── dm_user_tile.dart
    │       └── workspace_sidebar.dart
    └── chat/
        ├── chat_pane.dart
        └── widgets/
            ├── chat_header.dart
            ├── highlighted_text.dart
            ├── message_bubble.dart
            ├── message_input.dart
            ├── message_list.dart
            └── message_search_bar.dart
```

## Setup Instructions

```bash
# 1. Install dependencies
flutter pub get

# 2. Run static analysis
flutter analyze

# 3. Run widget tests
flutter test

# 4. Run the app
flutter run
```

## Build Release Android APK

```bash
flutter build apk --release
```

The release APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.
# int_proj_dipanshu
