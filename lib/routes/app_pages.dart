import 'package:get/get.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/main/bindings/main_binding.dart';
import '../modules/main/views/main_view.dart';

import '../modules/timetable/bindings/timetable_binding.dart';
import '../modules/timetable/views/timetable_view.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String main = '/main';
  static const String timetable = '/timetable';
}

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainView(),
      binding: MainBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 800),
    ),

    GetPage(
      name: AppRoutes.timetable,
      page: () => const TimetableView(),
      binding: TimetableBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
