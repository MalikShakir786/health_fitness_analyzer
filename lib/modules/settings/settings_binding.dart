import 'package:get/get.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SettingsController());
  }
}

class SettingsController extends GetxController {
  final pushNotifications = true.obs;
  final emailUpdates = false.obs;
  final darkMode = true.obs;
}
