import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pages/ai_advisor_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/home_page.dart';
import 'pages/input_page.dart';
import 'services/storage_service.dart';
import 'services/translation_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Get.putAsync<StorageService>(() => StorageService().init());
  Get.put(LanguageController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Emotional Recorder',
      theme: AppTheme.light,
      translations: TranslationService(),
      locale: TranslationService.zhCN,
      fallbackLocale: TranslationService.fallbackLocale,
      home: const HomePage(),
      getPages: [
        GetPage(name: '/', page: () => const HomePage()),
        GetPage(name: '/input', page: () => const InputPage()),
        GetPage(name: '/dashboard', page: () => const DashboardPage()),
        GetPage(name: '/oracle', page: () => const AiAdvisorPage()),
      ],
    );
  }
}
