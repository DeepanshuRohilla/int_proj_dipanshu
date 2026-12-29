import 'package:get/get.dart';

import '../../views/auth/auth_screen.dart';
import '../../views/home/home_screen.dart';
import 'app_routes.dart';

/// Route table mapping named routes to their corresponding screens.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.auth,
      page: () => const AuthScreen(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
    ),
  ];
}
