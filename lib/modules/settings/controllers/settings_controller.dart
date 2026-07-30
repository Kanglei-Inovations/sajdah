import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../home/controllers/home_controller.dart';

class SettingsController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  final RxString selectedLanguage = ''.obs;
  final RxString selectedTheme = ''.obs;
  final RxString selectedCalcMethod = ''.obs;
  final RxString selectedAsrMethod = ''.obs;
  final RxString selectedLocationName = ''.obs;

  // Alarms offsets mapping
  final RxMap<String, int> alarms = <String, int>{}.obs;

  final List<Map<String, String>> languages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'hi', 'name': 'हिन्दी'},
    {'code': 'ur', 'name': 'اردو'},
    {'code': 'bn', 'name': 'বাংলা'},
    {'code': 'mni', 'name': 'Manipuri'},
  ];

  final List<String> themes = ['light', 'dark', 'auto'];

  final List<String> calcMethods = [
    'Karachi',
    'MWL',
    'ISNA',
    'Egypt',
    'Makkah',
    'Dubai',
    'Singapore',
    'Turkey',
  ];

  final List<String> asrMethods = ['Hanafi', 'Shafi'];

  // Offline preloaded locations database
  final List<Map<String, dynamic>> locations = [
    {'name': 'Imphal, Manipur', 'lat': 24.8170, 'lng': 93.9368},
    {'name': 'Kolkata, West Bengal', 'lat': 22.5726, 'lng': 88.3639},
    {'name': 'New Delhi, Delhi', 'lat': 28.6139, 'lng': 77.2090},
    {'name': 'Mumbai, Maharashtra', 'lat': 19.0760, 'lng': 72.8777},
    {'name': 'Dhaka, Bangladesh', 'lat': 23.8103, 'lng': 90.4125},
    {'name': 'Karachi, Pakistan', 'lat': 24.8607, 'lng': 67.0011},
    {'name': 'Mecca, Saudi Arabia', 'lat': 21.3891, 'lng': 39.8579},
  ];

  @override
  void onInit() {
    super.onInit();
    selectedLanguage.value = _storageService.languageCode;
    selectedTheme.value = _storageService.themeMode;
    selectedCalcMethod.value = _storageService.calculationMethod;
    selectedAsrMethod.value = _storageService.asrMethod;
    selectedLocationName.value = _storageService.locationName;
    alarms.assignAll(_storageService.prayerAlarms);
  }

  void changeLanguage(String code) {
    selectedLanguage.value = code;
    _storageService.languageCode = code;
    Get.updateLocale(Locale(code));
  }

  void changeTheme(String mode) {
    selectedTheme.value = mode;
    _storageService.themeMode = mode;
    if (mode == 'light') {
      Get.changeThemeMode(ThemeMode.light);
    } else if (mode == 'dark') {
      Get.changeThemeMode(ThemeMode.dark);
    } else {
      Get.changeThemeMode(ThemeMode.system);
    }
  }

  void changeCalcMethod(String method) {
    selectedCalcMethod.value = method;
    _storageService.calculationMethod = method;
    _triggerRecalculation();
  }

  void changeAsrMethod(String method) {
    selectedAsrMethod.value = method;
    _storageService.asrMethod = method;
    _triggerRecalculation();
  }

  void changeLocation(Map<String, dynamic> loc) {
    selectedLocationName.value = loc['name'];
    _storageService.locationName = loc['name'];
    _storageService.latitude = loc['lat'];
    _storageService.longitude = loc['lng'];
    _triggerRecalculation();
  }

  void changeAlarmOffset(String prayer, int offset) {
    alarms[prayer] = offset;
    _storageService.prayerAlarms = Map<String, int>.from(alarms);
    _triggerRecalculation();
  }

  void _triggerRecalculation() {
    try {
      final homeController = Get.find<HomeController>();
      homeController.refreshAll();
    } catch (_) {}
  }
}
