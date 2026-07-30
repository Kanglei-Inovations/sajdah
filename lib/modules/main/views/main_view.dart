import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/main_controller.dart';
import '../../home/views/home_view.dart';
import '../../qibla/views/qibla_view.dart';
import '../../dua/views/dua_view.dart';
import '../../live_event/views/live_event_view.dart';
import '../../settings/views/settings_view.dart';
import '../../../widgets/custom_bottom_nav.dart';

class MainView extends GetView<MainController> {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody:
          true, // Crucial for letting content scroll underneath the glass bottom bar
      body: PageView(
        controller: controller.pageController,
        onPageChanged: controller.onPageChanged,
        physics:
            const NeverScrollableScrollPhysics(), // Prevent horizontal swipe gesture, tab navigation only
        children: const [
          HomeView(),
          QiblaView(),
          DuaView(),
          LiveEventView(),
          SettingsView(),
        ],
      ),

      bottomNavigationBar: Obx(
        () => CustomBottomNavBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
        ),
      ),
    );
  }
}
