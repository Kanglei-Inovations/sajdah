import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StorageService extends GetxService {
  late GetStorage _box;

  Future<StorageService> init() async {
    await GetStorage.init();
    _box = GetStorage();

    // Auto-populate monthly timetable assets into storage for all 12 months
    final months = [
      'january',
      'february',
      'march',
      'april',
      'may',
      'june',
      'july',
      'august',
      'september',
      'october',
      'november',
      'december',
    ];

    final Map<String, dynamic> combinedMap = Map<String, dynamic>.from(
      manualTimetable,
    );

    for (final m in months) {
      try {
        final jsonString = await rootBundle.loadString(
          'assets/data/${m}_timetable.json',
        );
        final List<dynamic> jsonList = jsonDecode(jsonString);
        for (var item in jsonList) {
          if (item is Map<String, dynamic> && item.containsKey('date')) {
            final dateStr = item['date'].toString();
            // Store if not manually overwritten
            if (!combinedMap.containsKey(dateStr)) {
              combinedMap[dateStr] = {
                'sehri': item['sahri_loishinba'] ?? item['sehri'],
                'fajr': item['fajar_namaz'] ?? item['fajr'],
                'sunrise': item['numit_thokpa'] ?? item['sunrise'],
                'ishraq': item['ishraq_namaz'],
                'numit_yungba': item['numit_yungba'],
                'zuhr': item['zuhar_namaz'] ?? item['zuhr'],
                'asr': item['asar_namaz'] ?? item['asr'],
                'makruh': item['makruh_matam'],
                'maghrib': item['maghrib_namaz_iftar'] ?? item['maghrib'],
                'isha': item['esha_namaz'] ?? item['isha'],
              };
            }
          }
        }
      } catch (e) {
        // Fallback silently if asset is missing
      }
    }
    saveManualTimetable(combinedMap);

    return this;
  }

  // Language Settings
  String get languageCode => _box.read('lang_code') ?? 'en';
  set languageCode(String value) => _box.write('lang_code', value);

  // Theme Settings ('light', 'dark', 'auto')
  String get themeMode => _box.read('theme_mode') ?? 'dark';
  set themeMode(String value) => _box.write('theme_mode', value);

  // Calculation Settings
  String get calculationMethod => _box.read('calc_method') ?? 'Karachi';
  set calculationMethod(String value) => _box.write('calc_method', value);

  String get asrMethod => _box.read('asr_method') ?? 'Hanafi';
  set asrMethod(String value) => _box.write('asr_method', value);

  // Location Settings
  String get locationName => _box.read('location_name') ?? 'Imphal, Manipur';
  set locationName(String value) => _box.write('location_name', value);

  double get latitude => _box.read('latitude') ?? 24.8170;
  set latitude(double value) => _box.write('latitude', value);

  double get longitude => _box.read('longitude') ?? 93.9368;
  set longitude(double value) => _box.write('longitude', value);

  // Alarms Settings (Fajr, Zuhr, Asr, Maghrib, Isha)
  // Map of prayer name to custom minutes offset (e.g. 0 = on time, -15 = 15 mins before, etc.) or -999 for silent
  Map<String, int> get prayerAlarms {
    final Map<dynamic, dynamic>? stored = _box.read('prayer_alarms');
    if (stored != null) {
      return stored.map((key, value) => MapEntry(key.toString(), value as int));
    }
    return {'fajr': 0, 'zuhr': 0, 'asr': 0, 'maghrib': 0, 'isha': 0};
  }

  set prayerAlarms(Map<String, int> value) =>
      _box.write('prayer_alarms', value);

  // Bookmarked Duas
  List<String> get bookmarkedDuas =>
      List<String>.from(_box.read('bookmarked_duas') ?? []);

  void toggleDuaBookmark(String duaId) {
    final list = bookmarkedDuas;
    if (list.contains(duaId)) {
      list.remove(duaId);
    } else {
      list.add(duaId);
    }
    _box.write('bookmarked_duas', list);
  }

  // Prayer Tracking
  // Key format: 'yyyy-MM-dd'
  // Value: Map of prayer string to boolean (completed = true, missed = false)
  Map<String, dynamic> getTrackingForDate(String dateStr) {
    return _box.read('tracking_$dateStr') ?? {};
  }

  void saveTrackingForDate(String dateStr, Map<String, dynamic> data) {
    _box.write('tracking_$dateStr', data);
  }

  // Manual Timetable storage
  // Key format: 'manual_timetable'
  // Value: Map of 'yyyy-MM-dd' -> Map of prayer times
  Map<String, dynamic> get manualTimetable =>
      _box.read('manual_timetable') ?? {};

  void saveManualTimetable(Map<String, dynamic> timetable) {
    _box.write('manual_timetable', timetable);
  }

  Map<String, String>? getManualTimesForDate(String dateStr) {
    final timetable = manualTimetable;
    if (timetable.containsKey(dateStr)) {
      final val = timetable[dateStr];
      if (val is Map) {
        return val.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    }
    return null;
  }
}
