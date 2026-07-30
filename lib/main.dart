import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/services/storage_service.dart';
import 'core/services/clock_service.dart';
import 'core/services/notification_service.dart';
import 'data/repository/prayer_repository.dart';
import 'core/localization/app_translations.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Core Services asynchronously
  final storage = await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => ClockService().init());
  await Get.putAsync(() => NotificationService().init());

  // Inject Repository
  Get.put(PrayerRepository());

  // Determine initial theme mode
  ThemeMode initialThemeMode;
  switch (storage.themeMode) {
    case 'light':
      initialThemeMode = ThemeMode.light;
      break;
    case 'dark':
      initialThemeMode = ThemeMode.dark;
      break;
    default:
      initialThemeMode = ThemeMode.system;
      break;
  }

  runApp(
    MyApp(
      initialThemeMode: initialThemeMode,
      initialLanguageCode: storage.languageCode,
    ),
  );
}

class MyApp extends StatelessWidget {
  final ThemeMode initialThemeMode;
  final String initialLanguageCode;

  const MyApp({
    super.key,
    required this.initialThemeMode,
    required this.initialLanguageCode,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Sajdah',
      debugShowCheckedModeBanner: false,

      // Theme settings
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: initialThemeMode,

      // Localization settings
      translations: AppTranslations(),
      locale: Locale(initialLanguageCode),
      fallbackLocale: const Locale('en'),

      // Page Navigation settings
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,
    );
  }
}
