import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/bindings/app_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'core/constants/app_constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Only used to remember the logged-in user session across restarts.
  final prefs = await SharedPreferences.getInstance();
  Get.put<SharedPreferences>(prefs, permanent: true);

  final isLoggedIn = prefs.containsKey(AuthController.loggedInUserKey);
  runApp(SlackLiteApp(initialRoute: isLoggedIn ? AppRoutes.home : AppRoutes.auth));
}

/// Root GetX application widget configuring theme, bindings, and named routes.
class SlackLiteApp extends StatelessWidget {
  final String initialRoute;

  const SlackLiteApp({
    super.key,
    required this.initialRoute,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: AppBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    );
  }
}
