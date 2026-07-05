import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_fitness_analyzer/constants/theme.dart';
import 'package:health_fitness_analyzer/utilities/auth_manager.dart';
import 'profile_binding.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject controller manually because Profile is inside IndexedStack and its binding might not be called automatically by GetX named routing unless we bind it to the dashboard. But Get.lazyPut it in DashboardBinding is better, or we can just Get.put here if not found.
    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController());
    }

    final user = Get.find<AuthManager>().user.value;
    final formKey = GlobalKey<FormState>();
    
    final nameController = TextEditingController(text: user?.name);
    final heightController = TextEditingController(text: user?.height?.toString() ?? '');
    final ageController = TextEditingController(text: user?.age?.toString() ?? '');
    final selectedGender = Rx<String?>(user?.gender);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            onPressed: () {
              // Logout logic
              Get.dialog(
                AlertDialog(
                  backgroundColor: AppColors.surface,
                  title: const Text('Logout', style: TextStyle(color: AppColors.textPrimary)),
                  content: const Text('Are you sure you want to logout?', style: TextStyle(color: AppColors.textSecondary)),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Cancel', style: TextStyle(color: AppColors.textHint)),
                    ),
                    TextButton(
                      onPressed: () {
                        Get.back();
                        controller.logout();
                      },
                      child: const Text('Logout', style: TextStyle(color: AppColors.error)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                // Avatar
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      user?.name.substring(0, 1).toUpperCase() ?? 'U',
                      style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user?.email ?? '',
                  style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 32),

                // Edit Form
                TextFormField(
                  controller: nameController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline, color: AppColors.info),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: heightController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Height (cm)',
                          prefixIcon: Icon(Icons.height, color: AppColors.info),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: ageController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Age',
                          prefixIcon: Icon(Icons.cake_outlined, color: AppColors.info),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Obx(() => DropdownButtonFormField<String>(
                  initialValue: selectedGender.value,
                  dropdownColor: AppColors.surfaceLight,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icon(Icons.wc_outlined, color: AppColors.info),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (v) => selectedGender.value = v,
                )),
                const SizedBox(height: 32),

                Obx(() => SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value ? null : () {
                      if (formKey.currentState!.validate()) {
                        controller.updateProfile(
                          name: nameController.text.trim(),
                          height: heightController.text.isNotEmpty ? double.tryParse(heightController.text) : null,
                          age: ageController.text.isNotEmpty ? int.tryParse(ageController.text) : null,
                          gender: selectedGender.value,
                        );
                      }
                    },
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Save Changes'),
                  ),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
