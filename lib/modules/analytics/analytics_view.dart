import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_fitness_analyzer/constants/theme.dart';
import 'analytics_binding.dart';

class AnalyticsView extends GetView<AnalyticsController> {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AnalyticsController>()) {
      Get.lazyPut(() => AnalyticsController());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        final charts = controller.charts.value;
        if (charts == null || charts.isEmpty) {
          return const Center(child: Text('No chart data available.', style: TextStyle(color: AppColors.textSecondary)));
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchCharts(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (charts.containsKey('weight_trend'))
                _buildChartCard('Weight Trend', charts['weight_trend']!),
              const SizedBox(height: 24),
              if (charts.containsKey('calories_trend'))
                _buildChartCard('Calories Trend', charts['calories_trend']!),
              const SizedBox(height: 24),
              if (charts.containsKey('activity_distribution'))
                _buildChartCard('Activity Distribution', charts['activity_distribution']!),
              const SizedBox(height: 24),
              if (charts.containsKey('sleep_pattern'))
                _buildChartCard('Sleep Pattern', charts['sleep_pattern']!),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildChartCard(String title, String base64Image) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              base64Decode(base64Image),
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Icon(Icons.broken_image, color: AppColors.textHint, size: 48),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
