import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:int_proj/app/routes/app_routes.dart';
import 'package:int_proj/controllers/auth_controller.dart';
import 'package:int_proj/controllers/chat_controller.dart';
import 'package:int_proj/core/constants/app_constants.dart';
import 'package:int_proj/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    Get.put<SharedPreferences>(prefs, permanent: true);
  });

  tearDown(Get.reset);

  testWidgets('Shows login screen and validates empty fields', (tester) async {
    await tester.pumpWidget(const SlackLiteApp(initialRoute: AppRoutes.auth));
    await tester.pumpAndSettle();

    expect(find.text('SlackLite'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Logs in, clears unread count, sends message, and searches', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SlackLiteApp(initialRoute: AppRoutes.auth));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'testuser@gmail.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.workspaceName), findsOneWidget);
    expect(find.text('engineering'), findsOneWidget);

    final chat = Get.find<ChatController>();
    final engBefore = chat.channels
        .firstWhere((c) => c.id == 'c_engineering')
        .unreadCount;
    expect(engBefore, greaterThan(0));

    // Switch to #engineering and confirm unread badge clears in real time
    await tester.tap(find.text('engineering'));
    await tester.pumpAndSettle();

    final engAfter = chat.channels
        .firstWhere((c) => c.id == 'c_engineering')
        .unreadCount;
    expect(engAfter, 0);

    // Send a new message
    await tester.enterText(
      find.byType(TextField).last,
      'Hello from widget test!',
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(find.text('Hello from widget test!'), findsOneWidget);

    // Bonus: search highlights and reports matching message count
    await tester.tap(find.byTooltip('Search messages'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'widget test');
    await tester.pumpAndSettle();

    expect(find.text('1 match'), findsOneWidget);
  });

  testWidgets('DMs are private 2-way threads between logged-in users', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SlackLiteApp(initialRoute: AppRoutes.auth));
    await tester.pumpAndSettle();

    final auth = Get.find<AuthController>();
    final chat = Get.find<ChatController>();

    // Login as Test User and DM Sofia
    await auth.login(identifier: 'testuser@gmail.com', password: '123456');
    await tester.pumpAndSettle();
    chat.selectDm('u_sofia');
    chat.sendMessage('Secret DM for Sofia');
    await tester.pumpAndSettle();
    expect(find.text('Secret DM for Sofia'), findsOneWidget);

    // Login as Sofia: she sees Test User's DM
    await auth.logout();
    await auth.login(identifier: 'sofia@immverse.dev', password: '123456');
    await tester.pumpAndSettle();
    chat.selectDm('u_demo');
    await tester.pumpAndSettle();
    expect(find.text('Secret DM for Sofia'), findsOneWidget);

    // Login as Maya: she does NOT see Test User <-> Sofia's DM
    await auth.logout();
    await auth.login(identifier: 'maya@immverse.dev', password: '123456');
    await tester.pumpAndSettle();
    chat.selectDm('u_sofia');
    await tester.pumpAndSettle();
    expect(find.text('Secret DM for Sofia'), findsNothing);
  });
}
