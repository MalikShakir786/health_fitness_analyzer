import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_fitness_analyzer/constants/theme.dart';
import 'package:health_fitness_analyzer/models/workout_log.dart';
import 'package:intl/intl.dart';
import 'workout_bindings.dart';

class AddWorkoutView extends GetView<AddWorkoutController> {
  const AddWorkoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final typeCtrl = TextEditingController();
    final durationCtrl = TextEditingController();
    final caloriesCtrl = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Add Workout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              _buildField(typeCtrl, 'Workout Type (e.g. Cardio)', Icons.fitness_center),
              const SizedBox(height: 16),
              _buildField(durationCtrl, 'Duration (minutes)', Icons.timer, isNumber: true),
              const SizedBox(height: 16),
              _buildField(caloriesCtrl, 'Calories Burned', Icons.local_fire_department, isNumber: true),
              const SizedBox(height: 32),
              Obx(() => SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.isLoading.value ? null : () {
                    if (formKey.currentState!.validate()) {
                      final log = WorkoutLog(
                        date: DateTime.now().toIso8601String(),
                        exercise: typeCtrl.text,
                        duration: int.parse(durationCtrl.text),
                        caloriesBurned: int.parse(caloriesCtrl.text),
                      );
                      controller.submit(log);
                    }
                  },
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Workout'),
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

class WorkoutHistoryView extends GetView<WorkoutHistoryController> {
  const WorkoutHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Workout History')),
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
                title: Text(log.exercise),
                subtitle: Text('${log.duration} min | ${log.caloriesBurned} kcal'),
                trailing: Text(DateFormat.yMMMd().format(DateTime.parse(log.date)), style: const TextStyle(color: AppColors.textHint)),
              ),
            );
          },
        );
      }),
    );
  }
}
