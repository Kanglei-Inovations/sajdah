import 'dart:async';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ClockService extends GetxService {
  final Rx<DateTime> currentTime = DateTime.now().obs;
  final RxString gregorianDate = ''.obs;
  final RxString hijriDate = ''.obs;
  final RxString greetingKey = 'greeting_default'.obs;

  Timer? _timer;

  Future<ClockService> init() async {
    _updateClock();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
    return this;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void _updateClock() {
    final now = DateTime.now();
    currentTime.value = now;
    gregorianDate.value = DateFormat('EEEE, d MMMM yyyy').format(now);
    hijriDate.value = _calculateHijri(now);
    greetingKey.value = _determineGreetingKey(now.hour);
  }

  String _determineGreetingKey(int hour) {
    if (hour >= 5 && hour < 12) {
      return 'greeting_morning';
    } else if (hour >= 12 && hour < 17) {
      return 'greeting_afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'greeting_evening';
    } else {
      return 'greeting_night';
    }
  }

  /// Mathematical Tabular Hijri Calendar Converter (Tabular Islamic Calendar)
  String _calculateHijri(DateTime date) {
    int year = date.year;
    int month = date.month;
    int day = date.day;

    if (month < 3) {
      year -= 1;
      month += 12;
    }

    double a = (year / 100).floorToDouble();
    double b = (a / 4).floorToDouble();
    double c = 2.0 - a + b;
    double e = (365.25 * (year + 4716)).floorToDouble();
    double f = (30.6001 * (month + 1)).floorToDouble();
    double jd = c + day + e + f - 1524.5;

    // Julian Day epoch for Hijri Calendar (1 Muharram 1 AH)
    double epoch = 1948439.5;
    double diff = jd - epoch;

    // Cycle of 30 years (10631 days)
    int cycle = (diff / 10631.0).floor();
    double rem = diff % 10631.0;

    int hYear = cycle * 30;
    int hMonth = 1;
    int hDay = 1;

    // Tabular Islamic leap years in a 30-year cycle
    final List<int> leapYears = [2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29];

    double daySum = 0;
    for (int y = 1; y <= 30; y++) {
      bool isLeap = leapYears.contains(y);
      double yearDays = isLeap ? 355 : 354;
      if (rem < daySum + yearDays) {
        hYear += (y - 1);
        rem -= daySum;
        break;
      }
      daySum += yearDays;
    }

    // Determine month and day
    for (int m = 1; m <= 12; m++) {
      double monthDays = (m % 2 != 0) ? 30 : 29;
      // In leap year, 12th month has 30 days
      if (m == 12 && leapYears.contains(hYear % 30)) {
        monthDays = 30;
      }
      if (rem < monthDays) {
        hMonth = m;
        hDay = (rem + 1).toInt();
        break;
      }
      rem -= monthDays;
    }

    // Hijri month names
    final List<String> hijriMonths = [
      'Muharram',
      'Safar',
      'Rabi\' al-Awwal',
      'Rabi\' al-Thani',
      'Jumada al-Awwal',
      'Jumada al-Thani',
      'Rajab',
      'Sha\'ban',
      'Ramadan',
      'Shawwal',
      'Dhu al-Qa\'dah',
      'Dhu al-Hijjah',
    ];

    // Safe boundary check
    if (hMonth < 1 || hMonth > 12) hMonth = 1;

    return '$hDay ${hijriMonths[hMonth - 1]} $hYear';
  }
}
