import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_fitness_analyzer/constants/theme.dart';
import 'package:health_fitness_analyzer/models/food_log.dart';
import 'package:intl/intl.dart';
import 'food_bindings.dart';

class AddFoodView extends GetView<AddFoodController> {
  const AddFoodView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final mealTypeCtrl = TextEditingController();
    final foodNameCtrl = TextEditingController();
    final caloriesCtrl = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Add Meal')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              _buildField(mealTypeCtrl, 'Meal Type (e.g. Breakfast)', Icons.restaurant_menu),
              const SizedBox(height: 16),
              _buildField(foodNameCtrl, 'Food Name', Icons.fastfood),
              const SizedBox(height: 16),
              _buildField(caloriesCtrl, 'Calories', Icons.local_fire_department, isNumber: true),
              const SizedBox(height: 32),
              Obx(() => SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.isLoading.value ? null : () {
                    if (formKey.currentState!.validate()) {
                      final log = FoodLog(
                        date: DateTime.now().toIso8601String(),
                        mealType: mealTypeCtrl.text,
                        foodName: foodNameCtrl.text,
                        calories: int.parse(caloriesCtrl.text),
                      );
                      controller.submit(log);
                    }
                  },
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Meal'),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: AppColors.primary)),
      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
    );
  }
}

class FoodHistoryView extends GetView<FoodHistoryController> {
  const FoodHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Food History')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.logs.isEmpty) {
          return const Center(child: Text('No data found.', style: TextStyle(color: AppColors.textSecondary)));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.logs.length,
          itemBuilder: (context, index) {
            final log = controller.logs[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: AppColors.surface,
              child: ListTile(
                title: Text(log.foodName),
                subtitle: Text('${log.mealType} | ${log.calories} kcal'),
                trailing: Text(DateFormat.yMMMd().format(DateTime.parse(log.date)), style: const TextStyle(color: AppColors.textHint)),
              ),
            );
          },
        );
      }),
    );
  }
}
