import 'package:get/get.dart';
import 'package:health_fitness_analyzer/models/user.dart';
import 'package:health_fitness_analyzer/utilities/storage_service.dart';

class AuthManager extends GetxService {
  final StorageService _storage = Get.find<StorageService>();

  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isAuthenticated = false.obs;

  Future<AuthManager> init() async {
    final storedUser = _storage.getUser();
    final token = _storage.getToken();

    if (storedUser != null && token != null) {
      user.value = storedUser;
      isAuthenticated.value = true;
    }
    return this;
  }

  void login(UserModel newUser, String token) {
    user.value = newUser;
    isAuthenticated.value = true;
    _storage.saveUser(newUser);
    _storage.saveToken(token);
  }

  void logout() {
    user.value = null;
    isAuthenticated.value = false;
    _storage.clearAll();
  }

  void updateUser(UserModel updatedUser) {
    user.value = updatedUser;
    _storage.saveUser(updatedUser);
  }
}
