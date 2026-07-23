import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/prayer_engine.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/controllers/home_controller.dart';

class TimetableController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final ImagePicker _picker = ImagePicker();

  final RxInt selectedMonth = DateTime.now().month.obs;
  final RxInt selectedYear = DateTime.now().year.obs;
  final RxString searchQuery = ''.obs;

  final RxList<Map<String, dynamic>> monthlyTimetable = <Map<String, dynamic>>[].obs;
  final RxBool isOcrLoading = false.obs;
  
  // Temporary map to hold parsed/OCR detected timetable preview
  // Key format: 'yyyy-MM-dd' -> Map of prayer times
  final RxMap<String, Map<String, String>> tempScannedTimetable = <String, Map<String, String>>{}.obs;

  final List<String> monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  @override
  void onInit() {
    super.onInit();
    generateTimetable();
    
    // Refresh if home controller triggers a refresh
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

      // Also check if we have manual entry specifically for formatting
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final isManual = _storageService.getManualTimesForDate(dateStr) != null;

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
        'isManual': isManual,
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

  // --- Manual Management & OCR Methods ---

  void saveManualDay(String dateStr, Map<String, String> times) {
    final currentManual = Map<String, dynamic>.from(_storageService.manualTimetable);
    currentManual[dateStr] = times;
    _storageService.saveManualTimetable(currentManual);
    generateTimetable();
    
    // Refresh home screen and notifications
    try {
      final homeController = Get.find<HomeController>();
      homeController.refreshAll();
    } catch (_) {}
  }

  void clearMonthTimetable() {
    final currentManual = Map<String, dynamic>.from(_storageService.manualTimetable);
    final monthStr = selectedMonth.value.toString().padLeft(2, '0');
    final prefix = '${selectedYear.value}-$monthStr-';
    
    currentManual.removeWhere((key, value) => key.startsWith(prefix));
    _storageService.saveManualTimetable(currentManual);
    generateTimetable();
    
    // Refresh home screen and notifications
    try {
      final homeController = Get.find<HomeController>();
      homeController.refreshAll();
    } catch (_) {}
    
    Get.snackbar(
      'Cleared',
      'Cleared manual timetable for the selected month.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primary.withOpacity(0.9),
      colorText: Colors.white,
    );
  }

  Future<void> scanTimetableImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) return;
      
      isOcrLoading.value = true;
      
      final inputImage = InputImage.fromFilePath(image.path);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();
      
      parseAndSetOcrText(recognizedText.text);
    } catch (e) {
      Get.snackbar(
        'Scan Error',
        'Could not complete scanning: $e. You can still paste text manually.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isOcrLoading.value = false;
    }
  }

  void parseAndSetOcrText(String text) {
    final lines = text.split('\n');
    final Map<String, Map<String, String>> detected = {};
    
    // Pattern to identify hours/minutes format e.g. 04:30 or 4:30, or with optional am/pm
    final timeRegex = RegExp(r'\b\d{1,2}:\d{2}\s*(?:AM|PM|am|pm|Am|Pm)?\b');
    
    final int month = selectedMonth.value;
    final int year = selectedYear.value;
    
    for (var line in lines) {
      final matches = timeRegex.allMatches(line);
      if (matches.length >= 5) {
        final times = matches.map((m) => m.group(0)!).toList();
        
        // Extract day number (1-31)
        int? dayNum;
        final words = line.split(RegExp(r'\s+'));
        for (var word in words) {
          final clean = word.replaceAll(RegExp(r'[^\d]'), '');
          if (clean.isNotEmpty) {
            final val = int.tryParse(clean);
            if (val != null && val >= 1 && val <= 31) {
              dayNum = val;
              break;
            }
          }
        }
        
        if (dayNum == null) {
          final numbers = RegExp(r'\b\d{1,2}\b').allMatches(line);
          for (final n in numbers) {
            final val = int.tryParse(n.group(0)!);
            if (val != null && val >= 1 && val <= 31) {
              dayNum = val;
              break;
            }
          }
        }
        
        if (dayNum == null) continue;
        
        final date = DateTime(year, month, dayNum);
        final key = DateFormat('yyyy-MM-dd').format(date);
        
        String sehri = '--:--';
        String fajr = '--:--';
        String sunrise = '--:--';
        String zuhr = '--:--';
        String asr = '--:--';
        String maghrib = '--:--';
        String isha = '--:--';
        
        if (times.length == 5) {
          fajr = times[0];
          zuhr = times[1];
          asr = times[2];
          maghrib = times[3];
          isha = times[4];
        } else if (times.length == 6) {
          fajr = times[0];
          sunrise = times[1];
          zuhr = times[2];
          asr = times[3];
          maghrib = times[4];
          isha = times[5];
        } else if (times.length >= 7) {
          sehri = times[0];
          fajr = times[1];
          sunrise = times[2];
          zuhr = times[3];
          asr = times[4];
          maghrib = times[5];
          isha = times[6];
        }
        
        detected[key] = {
          'sehri': sehri,
          'fajr': fajr,
          'sunrise': sunrise,
          'zuhr': zuhr,
          'asr': asr,
          'maghrib': maghrib,
          'isha': isha,
        };
      }
    }
    
    tempScannedTimetable.assignAll(detected);
    
    if (detected.isNotEmpty) {
      Get.snackbar(
        'Scan Success',
        'Detected timetable for ${detected.length} days. Review and save below.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Scan Result',
        'No clear prayer rows detected. Try cropping the image or pasting the text manually.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.9),
        colorText: Colors.white,
      );
    }
  }

  void saveScannedTimetable() {
    final currentManual = Map<String, dynamic>.from(_storageService.manualTimetable);
    
    tempScannedTimetable.forEach((dateStr, times) {
      currentManual[dateStr] = times;
    });
    
    _storageService.saveManualTimetable(currentManual);
    tempScannedTimetable.clear();
    
    generateTimetable();
    
    try {
      final homeController = Get.find<HomeController>();
      homeController.refreshAll();
    } catch (_) {}
    
    Get.snackbar(
      'Saved Successfully',
      'Timetable has been successfully saved & updated.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
    );
  }
}
