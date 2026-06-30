import 'package:adhan/adhan.dart';
import '../../data/models/islamic_event.dart';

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
    params.madhab = asrMethod.toLowerCase() == 'hanafi' ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

  /// Calculates core and secondary Islamic events chronologically for a specific date.
  static List<IslamicEvent> generateEventsForDate(
    DateTime date, {
    required double latitude,
    required double longitude,
    required String method,
    required String asrMethod,
  }) {
    final coordinates = Coordinates(latitude, longitude);
    final params = _getParams(method, asrMethod);

    final todayComponents = DateComponents(date.year, date.month, date.day);
    final today = PrayerTimes(coordinates, todayComponents, params);

    final tomorrowDate = date.add(const Duration(days: 1));
    final tomorrowComponents = DateComponents(tomorrowDate.year, tomorrowDate.month, tomorrowDate.day);
    final tomorrow = PrayerTimes(coordinates, tomorrowComponents, params);

    final yesterdayDate = date.subtract(const Duration(days: 1));
    final yesterdayComponents = DateComponents(yesterdayDate.year, yesterdayDate.month, yesterdayDate.day);
    final yesterday = PrayerTimes(coordinates, yesterdayComponents, params);

    // Dynamic calculations for night-based times (Tahajjud)
    // 1. Last night's Tahajjud (runs from late night yesterday/early morning today until today's Fajr)
    final lastNightDuration = today.fajr.difference(yesterday.maghrib);
    final lastNightTahajjudStart = yesterday.maghrib.add(
      Duration(seconds: (lastNightDuration.inSeconds * 2 ~/ 3)),
    );

    // 2. Tonight's Tahajjud (runs from late night today/early morning tomorrow until tomorrow's Fajr)
    final tonightDuration = tomorrow.fajr.difference(today.maghrib);
    final tonightTahajjudStart = today.maghrib.add(
      Duration(seconds: (tonightDuration.inSeconds * 2 ~/ 3)),
    );

    final List<IslamicEvent> events = [];

    // Chronological order:
    // 1. Tahajjud Part 1 (from 12:00 AM to Today's Fajr)
    // If the last night Tahajjud start was yesterday, today's part starts at 12:00 AM and ends at Fajr.
    final todayMidnight = DateTime(date.year, date.month, date.day, 0, 0, 0);
    events.add(IslamicEvent(
      title: 'Tahajjud',
      arabicTitle: 'تهجد',
      icon: '🌌',
      startTime: lastNightTahajjudStart.isBefore(todayMidnight) ? todayMidnight : lastNightTahajjudStart,
      endTime: today.fajr,
      type: EventType.tahajjud,
    ));

    // 2. Sehri Ends (10 minutes before Fajr)
    final sehriEndTime = today.fajr.subtract(const Duration(minutes: 10));
    events.add(IslamicEvent(
      title: 'Sehri Ends',
      arabicTitle: 'سحري',
      icon: '🌙',
      startTime: sehriEndTime.subtract(const Duration(hours: 1)), // Mock duration of Sehri
      endTime: sehriEndTime,
      type: EventType.sehriEnds,
    ));

    // 3. Fajr (Obligatory Prayer)
    events.add(IslamicEvent(
      title: 'Fajr',
      arabicTitle: 'الفجر',
      icon: '🕌',
      startTime: today.fajr,
      endTime: today.sunrise,
      type: EventType.fajr,
    ));

    // 4. Sunrise
    final ishraqStartTime = today.sunrise.add(const Duration(minutes: 15));
    events.add(IslamicEvent(
      title: 'Sunrise',
      arabicTitle: 'الشروق',
      icon: '🌅',
      startTime: today.sunrise,
      endTime: ishraqStartTime,
      type: EventType.sunrise,
    ));

    // 5. Ishraq
    final chashtStartTime = today.sunrise.add(const Duration(minutes: 45));
    events.add(IslamicEvent(
      title: 'Ishraq',
      arabicTitle: 'إشراق',
      icon: '☀️',
      startTime: ishraqStartTime,
      endTime: chashtStartTime,
      type: EventType.ishraq,
    ));

    // 6. Chasht (Duha)
    final makruhStartTime = today.dhuhr.subtract(const Duration(minutes: 10));
    events.add(IslamicEvent(
      title: 'Chasht',
      arabicTitle: 'الضحى',
      icon: '🌞',
      startTime: chashtStartTime,
      endTime: makruhStartTime,
      type: EventType.chasht,
    ));

    // 7. Makruh (Zawal)
    events.add(IslamicEvent(
      title: 'Makruh',
      arabicTitle: 'زوال',
      icon: '⚠️',
      startTime: makruhStartTime,
      endTime: today.dhuhr,
      type: EventType.makruh,
    ));

    // 8. Zuhr (Obligatory Prayer)
    events.add(IslamicEvent(
      title: 'Zuhr',
      arabicTitle: 'الظهر',
      icon: '🕌',
      startTime: today.dhuhr,
      endTime: today.asr,
      type: EventType.zuhr,
    ));

    // 9. Asr (Obligatory Prayer)
    final sunsetStartTime = today.maghrib.subtract(const Duration(minutes: 5));
    events.add(IslamicEvent(
      title: 'Asr',
      arabicTitle: 'العصر',
      icon: '🕌',
      startTime: today.asr,
      endTime: sunsetStartTime,
      type: EventType.asr,
    ));

    // 10. Sunset
    events.add(IslamicEvent(
      title: 'Sunset',
      arabicTitle: 'الغروب',
      icon: '🌇',
      startTime: sunsetStartTime,
      endTime: today.maghrib,
      type: EventType.sunset,
    ));

    // 11. Maghrib (Obligatory Prayer)
    events.add(IslamicEvent(
      title: 'Maghrib',
      arabicTitle: 'المغرب',
      icon: '🕌',
      startTime: today.maghrib,
      endTime: today.isha,
      type: EventType.maghrib,
    ));

    // 12. Awwabin
    final awwabinEndTime = today.isha.subtract(const Duration(minutes: 10));
    events.add(IslamicEvent(
      title: 'Awwabin',
      arabicTitle: 'أوابين',
      icon: '🤲',
      startTime: today.maghrib.add(const Duration(minutes: 15)),
      endTime: awwabinEndTime,
      type: EventType.awwabin,
    ));

    // 13. Isha (Obligatory Prayer)
    events.add(IslamicEvent(
      title: 'Isha',
      arabicTitle: 'العشاء',
      icon: '🕌',
      startTime: today.isha,
      endTime: tonightTahajjudStart,
      type: EventType.isha,
    ));

    // 14. Tahajjud Part 2 (Tonight's Tahajjud, starting from tonight's Tahajjud start time to midnight)
    final todayEnd = DateTime(date.year, date.month, date.day, 23, 59, 59);
    events.add(IslamicEvent(
      title: 'Tahajjud',
      arabicTitle: 'تهجد',
      icon: '🌌',
      startTime: tonightTahajjudStart,
      endTime: todayEnd,
      type: EventType.tahajjud,
    ));

    return events;
  }
}
