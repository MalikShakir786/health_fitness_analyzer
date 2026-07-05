import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_fitness_analyzer/constants/theme.dart';
import 'package:health_fitness_analyzer/utilities/auth_manager.dart';
import 'package:health_fitness_analyzer/routes/app_routes.dart';

import 'package:health_fitness_analyzer/modules/analytics/analytics_view.dart';
import 'package:health_fitness_analyzer/modules/chat/chat_view.dart';
import 'package:health_fitness_analyzer/modules/profile/profile_view.dart';
import 'dashboard_binding.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => IndexedStack(
        index: controller.currentIndex.value,
        children: const [
          _DashboardBody(),
          AnalyticsView(),
          ChatView(),
          ProfileView(),
        ],
      )),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.surfaceLight.withValues(alpha: 0.5), width: 1),
          ),
        ),
        child: Obx(() => BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.analytics_rounded), label: 'Analytics'),
            BottomNavigationBarItem(icon: Icon(Icons.smart_toy_rounded), label: 'AI Chat'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        )),
      ),
    );
  }
}

class _DashboardBody extends GetView<DashboardController> {
  const _DashboardBody();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.darkGradient),
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.fetchDashboard(),
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(context),
                const SizedBox(height: 24),

                // Quick Actions
                _buildQuickActions(context),
                const SizedBox(height: 24),

                // Today's Summary
                const Text(
                  "Today's Summary",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                _buildSummaryGrid(context),
                const SizedBox(height: 24),

                // BMI Card
                _buildBmiCard(context),
                const SizedBox(height: 24),

                // AI Insights
                _buildInsightsSection(context),
                const SizedBox(height: 24),

                // History shortcuts
                _buildHistorySection(context),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final user = Get.find<AuthManager>().user.value;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user?.name ?? 'User'} 👋',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Track your health today',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.settings),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.settings_outlined, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        _QuickActionButton(
          icon: Icons.monitor_heart_outlined,
          label: 'Health',
          gradient: AppColors.primaryGradient,
          onTap: () => Get.toNamed(AppRoutes.healthAdd),
        ),
        const SizedBox(width: 12),
        _QuickActionButton(
          icon: Icons.fitness_center_rounded,
          label: 'Workout',
          gradient: AppColors.accentGradient,
          onTap: () => Get.toNamed(AppRoutes.workoutAdd),
        ),
        const SizedBox(width: 12),
        _QuickActionButton(
          icon: Icons.restaurant_rounded,
          label: 'Meal',
          gradient: const LinearGradient(
            colors: [Color(0xFF00D9A6), Color(0xFF00B4D8)],
          ),
          onTap: () => Get.toNamed(AppRoutes.foodAdd),
        ),
      ],
    );
  }

  Widget _buildSummaryGrid(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.summary.value == null) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      }

      final today = controller.summary.value?.today;
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: [
          _SummaryCard(
            icon: Icons.local_fire_department_rounded,
            label: 'Calories',
            value: '${today?.caloriesConsumed ?? 0}',
            unit: 'kcal',
            color: const Color(0xFFFF6584),
          ),
          _SummaryCard(
            icon: Icons.water_drop_rounded,
            label: 'Water',
            value: '${today?.waterIntake.toStringAsFixed(1) ?? '0.0'}',
            unit: 'L',
            color: const Color(0xFF4ECDC4),
          ),
          _SummaryCard(
            icon: Icons.monitor_weight_rounded,
            label: 'Weight',
            value: today?.weight?.toStringAsFixed(1) ?? '--',
            unit: 'kg',
            color: const Color(0xFF6C63FF),
          ),
          _SummaryCard(
            icon: Icons.bedtime_rounded,
            label: 'Sleep',
            value: today?.sleepHours?.toStringAsFixed(1) ?? '--',
            unit: 'hrs',
            color: const Color(0xFFFFB347),
          ),
          _SummaryCard(
            icon: Icons.directions_run_rounded,
            label: 'Exercise',
            value: '${today?.exerciseMinutes ?? 0}',
            unit: 'min',
            color: const Color(0xFF00D9A6),
          ),
          _SummaryCard(
            icon: Icons.favorite_rounded,
            label: 'Heart Rate',
            value: today?.heartRate?.toString() ?? '--',
            unit: 'BPM',
            color: const Color(0xFFFF6B6B),
          ),
        ],
      );
    });
  }

  Widget _buildBmiCard(BuildContext context) {
    return Obx(() {
      final bmi = controller.summary.value?.bmi;
      final category = controller.summary.value?.bmiCategory;
      if (bmi == null) return const SizedBox.shrink();

      Color categoryColor;
      switch (category) {
        case 'Underweight':
          categoryColor = AppColors.warning;
          break;
        case 'Normal':
          categoryColor = AppColors.success;
          break;
        case 'Overweight':
          categoryColor = AppColors.warning;
          break;
        default:
          categoryColor = AppColors.error;
      }

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              categoryColor.withValues(alpha: 0.15),
              AppColors.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: categoryColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: categoryColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  bmi.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: categoryColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BMI',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category ?? '',
                    style: TextStyle(fontSize: 14, color: categoryColor, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textHint),
          ],
        ),
      );
    });
  }

  Widget _buildInsightsSection(BuildContext context) {
    return Obx(() {
      final List<dynamic> insights = controller.summary.value?.insights ?? [];
      if (insights.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_awesome, size: 16, color: Colors.white),
              ),
              const SizedBox(width: 10),
              const Text(
                'AI Insights',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...insights.map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    insight.toString(),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              )),
        ],
      );
    });
  }

  Widget _buildHistorySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'History',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _HistoryTile(
                icon: Icons.monitor_heart_outlined,
                label: 'Health',
                color: AppColors.primary,
                onTap: () => Get.toNamed(AppRoutes.healthHistory),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _HistoryTile(
                icon: Icons.fitness_center_rounded,
                label: 'Workouts',
                color: AppColors.error,
                onTap: () => Get.toNamed(AppRoutes.workoutHistory),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _HistoryTile(
                icon: Icons.restaurant_rounded,
                label: 'Meals',
                color: AppColors.secondary,
                onTap: () => Get.toNamed(AppRoutes.foodHistory),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Reusable Widgets
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: gradient.colors.first.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, size: 28, color: Colors.white),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  unit,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _HistoryTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
