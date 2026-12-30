import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'views/auth/auth_screen.dart';
import 'views/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Only used to remember the logged-in user session across restarts.
  final prefs = await SharedPreferences.getInstance();
  final authProvider = AuthProvider(prefs);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => ChatProvider(authProvider)),
      ],
      child: const SlackLiteApp(),
    ),
  );
}

/// Root widget that switches between [AuthScreen] and [HomeScreen] via Provider.
class SlackLiteApp extends StatelessWidget {
  const SlackLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isAuthenticated;

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: isLoggedIn ? const HomeScreen() : const AuthScreen(),
    );
  }
}
