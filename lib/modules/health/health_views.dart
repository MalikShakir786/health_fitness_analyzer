import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_fitness_analyzer/constants/theme.dart';
import 'package:health_fitness_analyzer/models/health_log.dart';
import 'package:intl/intl.dart';
import 'health_bindings.dart';

class AddHealthEntryView extends GetView<AddHealthController> {
  const AddHealthEntryView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final weightCtrl = TextEditingController();
    final waterCtrl = TextEditingController();
    final sleepCtrl = TextEditingController();
    final stepsCtrl = TextEditingController();
    final heartCtrl = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Add Health Entry')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              _buildField(weightCtrl, 'Weight (kg)', Icons.monitor_weight),
              const SizedBox(height: 16),
              _buildField(waterCtrl, 'Water Intake (L)', Icons.water_drop),
              const SizedBox(height: 16),
              _buildField(sleepCtrl, 'Sleep (hrs)', Icons.bedtime),
              const SizedBox(height: 16),
              _buildField(stepsCtrl, 'Steps', Icons.directions_walk),
              const SizedBox(height: 16),
              _buildField(heartCtrl, 'Heart Rate (bpm)', Icons.favorite),
              const SizedBox(height: 32),
              Obx(() => SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.isLoading.value ? null : () {
                    if (formKey.currentState!.validate()) {
                      final log = HealthLog(
                        date: DateTime.now().toIso8601String(),
                        weight: double.tryParse(weightCtrl.text),
                        water: double.tryParse(waterCtrl.text),
                        sleep: double.tryParse(sleepCtrl.text),
                        steps: int.tryParse(stepsCtrl.text),
                        heartRate: int.tryParse(heartCtrl.text),
                      );
                      controller.submit(log);
                    }
                  },
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Entry'),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, IconData icon) {
    return TextFormField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: AppColors.primary)),
    );
  }
}

class HealthHistoryView extends GetView<HealthHistoryController> {
  const HealthHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Health History')),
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
                title: Text(DateFormat.yMMMd().format(DateTime.parse(log.date))),
                subtitle: Text('Weight: ${log.weight ?? '-'} kg | Water: ${log.water ?? '-'} L'),
              ),
            );
          },
        );
      }),
    );
  }
}
