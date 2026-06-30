enum EventType {
  sehriEnds,
  fajr,
  sunrise,
  ishraq,
  chasht,
  zuhr,
  asr,
  sunset,
  maghrib,
  isha,
  tahajjud,
  makruh,
  awwabin
}

enum PrayerStatus {
  completed,
  current,
  upcoming,
  missed,
  disabled
}

class IslamicEvent {
  final String title;
  final String arabicTitle;
  final String icon;
  final DateTime startTime;
  final DateTime endTime;
  final EventType type;
  PrayerStatus status;

  IslamicEvent({
    required this.title,
    required this.arabicTitle,
    required this.icon,
    required this.startTime,
    required this.endTime,
    required this.type,
    this.status = PrayerStatus.upcoming,
  });

  bool get isPrayer =>
      type == EventType.fajr ||
      type == EventType.zuhr ||
      type == EventType.asr ||
      type == EventType.maghrib ||
      type == EventType.isha;

  String get translationKey {
    switch (type) {
      case EventType.sehriEnds:
        return 'sehri_ends';
      case EventType.fajr:
        return 'fajr';
      case EventType.sunrise:
        return 'sunrise';
      case EventType.ishraq:
        return 'ishraq';
      case EventType.chasht:
        return 'chasht';
      case EventType.zuhr:
        return 'zuhr';
      case EventType.asr:
        return 'asr';
      case EventType.sunset:
        return 'sunset';
      case EventType.maghrib:
        return 'maghrib';
      case EventType.isha:
        return 'isha';
      case EventType.tahajjud:
        return 'tahajjud';
      case EventType.makruh:
        return 'makruh';
      case EventType.awwabin:
        return 'awwabin';
    }
  }
}
