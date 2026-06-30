import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/prayer_engine.dart';
import '../../home/controllers/home_controller.dart';

class TimetableController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  final RxInt selectedMonth = DateTime.now().month.obs;
  final RxInt selectedYear = DateTime.now().year.obs;
  final RxString searchQuery = ''.obs;

  final RxList<Map<String, dynamic>> monthlyTimetable = <Map<String, dynamic>>[].obs;

  final List<String> monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  @override
  void onInit() {
    super.onInit();
    generateTimetable();
    
    // Refresh if home controller triggers a refresh (e.g., location changes)
    try {
      final homeController = Get.find<HomeController>();
      ever(homeController.todayTimeline, (_) => generateTimetable());
    } catch (_) {}
  }

  void generateTimetable() {
    final List<Map<String, dynamic>> list = [];
    final int month = selectedMonth.value;
    final int year = selectedYear.value;

    final int daysInMonth = DateTime(year, month + 1, 0).day;
    final today = DateTime.now();

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final events = PrayerEngine.generateEventsForDate(
        date,
        latitude: _storageService.latitude,
        longitude: _storageService.longitude,
        method: _storageService.calculationMethod,
        asrMethod: _storageService.asrMethod,
      );

      final fajr = events.firstWhereOrNull((e) => e.title == 'Fajr')?.startTime;
      final sunrise = events.firstWhereOrNull((e) => e.title == 'Sunrise')?.startTime;
      final zuhr = events.firstWhereOrNull((e) => e.title == 'Zuhr')?.startTime;
      final asr = events.firstWhereOrNull((e) => e.title == 'Asr')?.startTime;
      final maghrib = events.firstWhereOrNull((e) => e.title == 'Maghrib')?.startTime;
      final isha = events.firstWhereOrNull((e) => e.title == 'Isha')?.startTime;
      final sehriEnds = events.firstWhereOrNull((e) => e.title == 'Sehri Ends')?.endTime;

      final isToday = today.year == date.year && today.month == date.month && today.day == date.day;

      list.add({
        'date': date,
        'dayStr': DateFormat('dd EEE').format(date),
        'sehri': sehriEnds != null ? DateFormat('hh:mm a').format(sehriEnds) : '--:--',
        'fajr': fajr != null ? DateFormat('hh:mm a').format(fajr) : '--:--',
        'sunrise': sunrise != null ? DateFormat('hh:mm a').format(sunrise) : '--:--',
        'zuhr': zuhr != null ? DateFormat('hh:mm a').format(zuhr) : '--:--',
        'asr': asr != null ? DateFormat('hh:mm a').format(asr) : '--:--',
        'maghrib': maghrib != null ? DateFormat('hh:mm a').format(maghrib) : '--:--',
        'isha': isha != null ? DateFormat('hh:mm a').format(isha) : '--:--',
        'isToday': isToday,
      });
    }

    monthlyTimetable.assignAll(list);
  }

  void changeMonth(int offset) {
    int month = selectedMonth.value + offset;
    int year = selectedYear.value;

    if (month > 12) {
      month = 1;
      year += 1;
    } else if (month < 1) {
      month = 12;
      year -= 1;
    }

    selectedMonth.value = month;
    selectedYear.value = year;
    generateTimetable();
  }

  List<Map<String, dynamic>> get filteredTimetable {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return monthlyTimetable;

    return monthlyTimetable.where((day) {
      final dateStr = (day['dayStr'] as String).toLowerCase();
      final dayNum = (day['date'] as DateTime).day.toString();
      return dateStr.contains(query) || dayNum.contains(query);
    }).toList();
  }
}
