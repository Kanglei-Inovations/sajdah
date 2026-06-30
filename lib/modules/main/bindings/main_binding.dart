import 'package:get/get.dart';
import '../controllers/main_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../timetable/controllers/timetable_controller.dart';
import '../../dua/controllers/dua_controller.dart';
import '../../live_event/controllers/live_event_controller.dart';
import '../../settings/controllers/settings_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MainController());
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<TimetableController>(() => TimetableController(), fenix: true);
    Get.lazyPut<DuaController>(() => DuaController(), fenix: true);
    Get.lazyPut<LiveEventController>(() => LiveEventController(), fenix: true);
    Get.lazyPut<SettingsController>(() => SettingsController(), fenix: true);
  }
}
