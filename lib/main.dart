import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:health_fitness_analyzer/constants/theme.dart';
import 'package:health_fitness_analyzer/routes/app_pages.dart';
import 'package:health_fitness_analyzer/routes/app_routes.dart';
import 'package:health_fitness_analyzer/utilities/storage_service.dart';
import 'package:health_fitness_analyzer/utilities/auth_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI overlay style for dark theme
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.surface,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Initialize global GetX services
  await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => AuthManager().init());

  runApp(const HealthFitnessApp());
}

class HealthFitnessApp extends StatelessWidget {
  const HealthFitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Health & Fitness',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}
