import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/chat_controller.dart';

/// Registers global GetX controllers for the app session.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(
      AuthController(Get.find<SharedPreferences>()),
      permanent: true,
    );
    Get.put<ChatController>(ChatController(), permanent: true);
  }
}
