import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../../../core/services/notification_service.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _startInitProcess();
  }

  Future<void> _startInitProcess() async {
    // Wait for the animation to play, and initialize services
    await Future.wait([
      Future.delayed(const Duration(milliseconds: 3200)),
      _initializeServices(),
    ]);
    
    Get.offAllNamed(AppRoutes.main);
  }

  Future<void> _initializeServices() async {
    // Services are initialized in main.dart, but we ensure notifications are configured
    try {
      final NotificationService notif = Get.find<NotificationService>();
      await notif.requestPermissions();
    } catch (_) {
      // In case services are not fully ready yet
    }
  }
}
