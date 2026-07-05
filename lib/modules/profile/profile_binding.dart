import 'package:get/get.dart';
import 'package:health_fitness_analyzer/repositories/auth_repository.dart';
import 'package:health_fitness_analyzer/utilities/auth_manager.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ProfileController());
  }
}

class ProfileController extends GetxController {
  final AuthRepository _repo = Get.find<AuthRepository>();
  final AuthManager _authManager = Get.find<AuthManager>();

  final isLoading = false.obs;
  final errorMessage = Rx<String?>(null);

  Future<void> updateProfile({
    String? name,
    double? height,
    int? age,
    String? gender,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final updatedUser = await _repo.updateProfile(
        name: name,
        height: height,
        age: age,
        gender: gender,
      );
      _authManager.updateUser(updatedUser);
      Get.snackbar('Success', 'Profile updated successfully');
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Error', errorMessage.value!);
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    _authManager.logout();
    Get.offAllNamed('/login');
  }
}
