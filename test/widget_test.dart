import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:int_proj/controllers/chat_controller.dart';
import 'package:int_proj/main.dart';

void main() {
  setUp(Get.reset);
  tearDown(Get.reset);

  testWidgets('Shows login screen and validates empty fields', (tester) async {
    await tester.pumpWidget(const SlackLiteApp());
    await tester.pumpAndSettle();

    expect(find.text('SlackLite'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email or username'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Logs in, clears unread count on channel switch, and sends message',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SlackLiteApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fill Demo Credentials'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Workspace shell renders with channels and DMs
    expect(find.text('Acme Workspace'), findsOneWidget);
    expect(find.text('engineering'), findsOneWidget);

    final chat = Get.find<ChatController>();
    final engBefore =
        chat.channels.firstWhere((c) => c.id == 'c_engineering').unreadCount;
    expect(engBefore, greaterThan(0));

    // Switch to #engineering and confirm unread badge clears in real time
    await tester.tap(find.text('engineering'));
    await tester.pumpAndSettle();

    final engAfter =
        chat.channels.firstWhere((c) => c.id == 'c_engineering').unreadCount;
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
}
