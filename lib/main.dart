import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/bindings/app_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'core/constants/app_constants.dart';

void main() {
  runApp(const SlackLiteApp());
}

/// Root GetX application widget configuring theme, bindings, and named routes.
class SlackLiteApp extends StatelessWidget {
  const SlackLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: AppBinding(),
      initialRoute: AppRoutes.auth,
      getPages: AppPages.pages,
    );
  }
}
