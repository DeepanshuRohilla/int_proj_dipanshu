# SlackLite — Flutter Chat UI Assignment

A clean, modern, Slack-inspired messaging frontend built with **Flutter** and **Provider** state management.

## Features Implemented

1. **Login / Signup UI**
   - Separate, readable `LoginForm` and `SignupForm` widgets.
   - Email-only login backed by an in-memory credentials list (all seeded users share password `123456`).
   - Only the currently logged-in user session is saved in `shared_preferences` so the app remembers login state across restarts.
   - Newly signed-up accounts are added to the in-memory credentials list and automatically appear in everyone else's DM list.

2. **Demo Accounts (all use password `123456`)**
   - `testuser@gmail.com` — Test User
   - `maya@immverse.dev` — Maya Patel
   - `liam@immverse.dev` — Liam O'Connor
   - `sofia@immverse.dev` — Sofia Chen
   - `noah@immverse.dev` — Noah Brooks

3. **Channel List**
   - Lists workspace channels (`#general`, `#engineering`, `#random`).
   - Clearly highlights the currently active channel.
   - Displays real-time **unread message count** badges.
   - Supports creating new channels via a modal dialog.

4. **Messages Screen**
   - Displays sender avatar, sender name, timestamp, day dividers (`Today`, `Yesterday`, etc.), and message content.
   - Scrollable message list anchored at the latest messages at the bottom, with automatic scroll when switching channels or sending a message.

5. **Direct Messages (DMs)**
   - Lists every other workspace user with online/away/offline presence indicators and unread badges.
   - True 2-way in-memory threads keyed by sorted user ID pair (`A↔B == B↔A`), so logging in as Sofia shows messages Test User sent her, while Maya cannot see them.

## State Management (Provider)

This project uses **Provider** (`provider`) with `ChangeNotifier` and `MultiProvider` to manage global state:

- **`AuthProvider`** (`lib/providers/auth_provider.dart`): Manages the active user session (persisted in `shared_preferences`), login/signup/logout flows, password visibility, error messages, and the in-memory `credentials` list.
- **`ChatProvider`** (`lib/providers/chat_provider.dart`): Manages:
  - **Channels list** (`channels`, `createChannel`, `selectChannel`)
  - **Messages per channel** (`channelMessages`, `sendMessage`, `activeMessages`)
  - **Direct messages** (`dmUsers`, `dmMessages`, `dmUnreadCounts`, `selectDm`)
  - **Search & unread tracking** (`isSearchOpen`, `searchQuery`, `totalUnreadCount`)

In `main.dart`, `SlackLiteApp` watches `AuthProvider.isAuthenticated` to switch seamlessly between `AuthScreen` and `HomeScreen`.

## Bonus Features Implemented

- **Message Search with Highlighting**: Toggle the search icon in the chat header to highlight matching keywords across messages in the active channel or DM thread (case-insensitive) with a live match counter.
- **Real-time Unread Badge Indicators**: Unread counts appear on individual channels, DM contacts, the workspace header, and the mobile drawer button, clearing immediately when a conversation is opened.
- **Responsive Layout**: Pinned dark aubergine sidebar on tablet/desktop widths (`>= 768px`) and a slide-out navigation drawer on mobile widths.

## Project Structure

```text
lib/
├── main.dart
├── app/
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
├── providers/
│   ├── auth_provider.dart
│   └── chat_provider.dart
└── views/
    ├── auth/
    │   ├── auth_screen.dart
    │   └── widgets/
    │       ├── auth_error_banner.dart
    │       ├── auth_text_field.dart
    │       ├── login_form.dart
    │       └── signup_form.dart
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
flutter pub get
flutter analyze
flutter test
flutter run
```

## Build Release Android APK

```bash
flutter build apk --release
```

The release APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.
