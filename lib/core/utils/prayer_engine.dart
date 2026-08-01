import 'package:flutter/foundation.dart';
import 'package:adhan/adhan.dart';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/models/islamic_event.dart';
import '../services/storage_service.dart';

class PrayerEngine {
  static CalculationParameters _getParams(String method, String asrMethod) {
    CalculationParameters params;
    switch (method.toLowerCase()) {
      case 'karachi':
        params = CalculationMethod.karachi.getParameters();
        break;
      case 'isna':
      case 'north_america':
        params = CalculationMethod.north_america.getParameters();
        break;
      case 'egypt':
        params = CalculationMethod.egyptian.getParameters();
        break;
      case 'makkah':
      case 'umm_al_qura':
        params = CalculationMethod.umm_al_qura.getParameters();
        break;
      case 'dubai':
        params = CalculationMethod.dubai.getParameters();
        break;
      case 'kuwait':
        params = CalculationMethod.kuwait.getParameters();
        break;
      case 'singapore':
        params = CalculationMethod.singapore.getParameters();
        break;
      case 'turkey':
        params = CalculationMethod.turkey.getParameters();
        break;
      default:
        params = CalculationMethod.muslim_world_league.getParameters();
        break;
    }
    params.madhab = asrMethod.toLowerCase() == 'hanafi'
        ? Madhab.hanafi
        : Madhab.shafi;
    return params;
  }

  static DateTime? _parseManualTime(DateTime date, String? timeStr) {
    if (timeStr == null || timeStr.trim().isEmpty || timeStr == '--:--') {
      return null;
    }
    try {
      var cleanStr = timeStr.trim().replaceAll(RegExp(r'\s+'), ' ');
      // Handle dot format e.g. "3.18 AM" -> "3:18 AM"
      cleanStr = cleanStr.replaceAllMapped(
        RegExp(r'^(\d{1,2})\.(\d{2})(\s*(?:AM|PM|am|pm))?$'),
        (m) => '${m[1]}:${m[2]}${m[3] ?? ""}',
      );

      int hour = 0;
      int minute = 0;

      final amPmRegex = RegExp(
        r'^(\d{1,2}):(\d{2})\s*(AM|PM|am|pm)$',
        caseSensitive: false,
      );
      final militaryRegex = RegExp(r'^(\d{1,2}):(\d{2})$');

      if (amPmRegex.hasMatch(cleanStr)) {
        final match = amPmRegex.firstMatch(cleanStr)!;
        hour = int.parse(match.group(1)!);
        minute = int.parse(match.group(2)!);
        final amPm = match.group(3)!.toUpperCase();
        if (amPm == 'PM' && hour < 12) {
          hour += 12;
        } else if (amPm == 'AM' && hour == 12) {
          hour = 0;
        }
      } else if (militaryRegex.hasMatch(cleanStr)) {
        final match = militaryRegex.firstMatch(cleanStr)!;
        hour = int.parse(match.group(1)!);
        minute = int.parse(match.group(2)!);
      } else {
        final format = DateFormat('h:mm a');
        final dt = format.parse(cleanStr);
        hour = dt.hour;
        minute = dt.minute;
      }

      return DateTime(date.year, date.month, date.day, hour, minute);
    } catch (e) {
      debugPrint('Error parsing time string $timeStr: $e');
      return null;
    }
  }

  static DateTime getFajrForDate(
    DateTime date,
    Coordinates coordinates,
    CalculationParameters params,
  ) {
    try {
      final storage = Get.find<StorageService>();
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final manualTimes = storage.getManualTimesForDate(dateStr);
      if (manualTimes != null && manualTimes['fajr'] != null) {
        final dt = _parseManualTime(date, manualTimes['fajr']);
        if (dt != null) return dt;
      }
    } catch (_) {}
    final todayComponents = DateComponents(date.year, date.month, date.day);
    final pTimes = PrayerTimes(coordinates, todayComponents, params);
    return pTimes.fajr;
  }

  static DateTime getMaghribForDate(
    DateTime date,
    Coordinates coordinates,
    CalculationParameters params,
  ) {
    try {
      final storage = Get.find<StorageService>();
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final manualTimes = storage.getManualTimesForDate(dateStr);
      if (manualTimes != null && manualTimes['maghrib'] != null) {
        final dt = _parseManualTime(date, manualTimes['maghrib']);
        if (dt != null) return dt;
      }
    } catch (_) {}
    final todayComponents = DateComponents(date.year, date.month, date.day);
    final pTimes = PrayerTimes(coordinates, todayComponents, params);
    return pTimes.maghrib;
  }

  /// Calculates core and secondary Islamic events chronologically for a specific date.
  /// Prioritizes manual timetable if available, otherwise falls back to calculated.
  static List<IslamicEvent> generateEventsForDate(
    DateTime date, {
    required double latitude,
    required double longitude,
    required String method,
    required String asrMethod,
  }) {
    final coordinates = Coordinates(latitude, longitude);
    final params = _getParams(method, asrMethod);

    // Check manual timetable
    DateTime? manualFajr;
    DateTime? manualSunrise;
    DateTime? manualZuhr;
    DateTime? manualAsr;
    DateTime? manualMaghrib;
    DateTime? manualIsha;
    DateTime? manualSehri;

    bool hasManual = false;
    try {
      final storage = Get.find<StorageService>();
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final manualTimes = storage.getManualTimesForDate(dateStr);
      if (manualTimes != null) {
        manualFajr = _parseManualTime(date, manualTimes['fajr']);
        manualSunrise = _parseManualTime(date, manualTimes['sunrise']);
        manualZuhr = _parseManualTime(date, manualTimes['zuhr']);
        manualAsr = _parseManualTime(date, manualTimes['asr']);
        manualMaghrib = _parseManualTime(date, manualTimes['maghrib']);
        manualIsha = _parseManualTime(date, manualTimes['isha']);
        manualSehri = _parseManualTime(date, manualTimes['sehri']);

        if (manualFajr != null &&
            manualSunrise != null &&
            manualZuhr != null &&
            manualAsr != null &&
            manualMaghrib != null &&
            manualIsha != null) {
          hasManual = true;
        }
      }
    } catch (_) {}

    final todayComponents = DateComponents(date.year, date.month, date.day);
    final today = PrayerTimes(coordinates, todayComponents, params);

    final fajr = hasManual ? manualFajr! : today.fajr;
    final sunrise = hasManual ? manualSunrise! : today.sunrise;
    final dhuhr = hasManual ? manualZuhr! : today.dhuhr;
    final asr = hasManual ? manualAsr! : today.asr;
    final maghrib = hasManual ? manualMaghrib! : today.maghrib;
    final isha = hasManual ? manualIsha! : today.isha;
    final sehriEndTime =
        manualSehri ?? fajr.subtract(const Duration(minutes: 10));

    // For Tahajjud, get yesterday maghrib and tomorrow fajr
    final yesterdayDate = date.subtract(const Duration(days: 1));
    final tomorrowDate = date.add(const Duration(days: 1));

    final yesterdayMaghrib = getMaghribForDate(
      yesterdayDate,
      coordinates,
      params,
    );
    final tomorrowFajr = getFajrForDate(tomorrowDate, coordinates, params);

    // 1. Last night's Tahajjud (runs from late night yesterday/early morning today until today's Fajr)
    final lastNightDuration = fajr.difference(yesterdayMaghrib);
    final lastNightTahajjudStart = yesterdayMaghrib.add(
      Duration(seconds: (lastNightDuration.inSeconds * 2 ~/ 3)),
    );

    // 2. Tonight's Tahajjud (runs from late night today/early morning tomorrow until tomorrow's Fajr)
    final tonightDuration = tomorrowFajr.difference(maghrib);
    final tonightTahajjudStart = maghrib.add(
      Duration(seconds: (tonightDuration.inSeconds * 2 ~/ 3)),
    );

    final List<IslamicEvent> events = [];

    // Chronological order:
    // 1. Tahajjud Part 1 (from 12:00 AM to Today's Fajr)
    final todayMidnight = DateTime(date.year, date.month, date.day, 0, 0, 0);
    events.add(
      IslamicEvent(
        title: 'Tahajjud',
        arabicTitle: 'تهجد',
        icon: '🌌',
        startTime: lastNightTahajjudStart.isBefore(todayMidnight)
            ? todayMidnight
            : lastNightTahajjudStart,
        endTime: fajr,
        type: EventType.tahajjud,
      ),
    );

    // 2. Sehri Ends
    events.add(
      IslamicEvent(
        title: 'Sehri Ends',
        arabicTitle: 'سحري',
        icon: '🌙',
        startTime: sehriEndTime.subtract(const Duration(hours: 1)),
        endTime: sehriEndTime,
        type: EventType.sehriEnds,
      ),
    );

    // 3. Fajr (Obligatory Prayer)
    events.add(
      IslamicEvent(
        title: 'Fajr',
        arabicTitle: 'الفجر',
        icon: '🕌',
        startTime: fajr,
        endTime: sunrise,
        type: EventType.fajr,
      ),
    );

    // 4. Sunrise
    final ishraqStartTime = sunrise.add(const Duration(minutes: 15));
    events.add(
      IslamicEvent(
        title: 'Sunrise',
        arabicTitle: 'الشروق',
        icon: '🌅',
        startTime: sunrise,
        endTime: ishraqStartTime,
        type: EventType.sunrise,
      ),
    );

    // 5. Ishraq
    final chashtStartTime = sunrise.add(const Duration(minutes: 45));
    events.add(
      IslamicEvent(
        title: 'Ishraq',
        arabicTitle: 'إشراق',
        icon: '☀️',
        startTime: ishraqStartTime,
        endTime: chashtStartTime,
        type: EventType.ishraq,
      ),
    );

    // 6. Chasht (Duha)
    final makruhStartTime = dhuhr.subtract(const Duration(minutes: 10));
    events.add(
      IslamicEvent(
        title: 'Chasht',
        arabicTitle: 'الضحى',
        icon: '🌞',
        startTime: chashtStartTime,
        endTime: makruhStartTime,
        type: EventType.chasht,
      ),
    );

    // 7. Makruh (Zawal)
    events.add(
      IslamicEvent(
        title: 'Makruh',
        arabicTitle: 'زوال',
        icon: '⚠️',
        startTime: makruhStartTime,
        endTime: dhuhr,
        type: EventType.makruh,
      ),
    );

    // 8. Zuhr (Obligatory Prayer)
    events.add(
      IslamicEvent(
        title: 'Zuhr',
        arabicTitle: 'الظهر',
        icon: '🕌',
        startTime: dhuhr,
        endTime: asr,
        type: EventType.zuhr,
      ),
    );

    // 9. Asr (Obligatory Prayer)
    final sunsetStartTime = maghrib.subtract(const Duration(minutes: 5));
    events.add(
      IslamicEvent(
        title: 'Asr',
        arabicTitle: 'العصر',
        icon: '🕌',
        startTime: asr,
        endTime: sunsetStartTime,
        type: EventType.asr,
      ),
    );

    // 10. Sunset
    events.add(
      IslamicEvent(
        title: 'Sunset',
        arabicTitle: 'الغروب',
        icon: '🌇',
        startTime: sunsetStartTime,
        endTime: maghrib,
        type: EventType.sunset,
      ),
    );

    // 11. Maghrib (Obligatory Prayer)
    events.add(
      IslamicEvent(
        title: 'Maghrib',
        arabicTitle: 'المغرب',
        icon: '🕌',
        startTime: maghrib,
        endTime: isha,
        type: EventType.maghrib,
      ),
    );

    // 12. Awwabin
    final awwabinEndTime = isha.subtract(const Duration(minutes: 10));
    events.add(
      IslamicEvent(
        title: 'Awwabin',
        arabicTitle: 'أوابين',
        icon: '🤲',
        startTime: maghrib.add(const Duration(minutes: 15)),
        endTime: awwabinEndTime,
        type: EventType.awwabin,
      ),
    );

    // 13. Isha (Obligatory Prayer)
    events.add(
      IslamicEvent(
        title: 'Isha',
        arabicTitle: 'العشاء',
        icon: '🕌',
        startTime: isha,
        endTime: tonightTahajjudStart,
        type: EventType.isha,
      ),
    );

    // 14. Tahajjud Part 2
    final todayEnd = DateTime(date.year, date.month, date.day, 23, 59, 59);
    events.add(
      IslamicEvent(
        title: 'Tahajjud',
        arabicTitle: 'تهجد',
        icon: '🌌',
        startTime: tonightTahajjudStart,
        endTime: todayEnd,
        type: EventType.tahajjud,
      ),
    );

    return events;
  }
}
