import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';
import '../../../core/services/clock_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/prayer_engine.dart';
import '../../../data/models/islamic_event.dart';
import '../../../data/models/dua_model.dart';
import '../../../data/repository/prayer_repository.dart';

import '../../../data/models/mosque.dart';
import '../../../data/repository/mosque_repository.dart';

class HomeController extends GetxController {
  final ClockService _clockService = Get.find<ClockService>();
  final StorageService _storageService = Get.find<StorageService>();
  final NotificationService _notificationService =
      Get.find<NotificationService>();
  final PrayerRepository _repository = Get.find<PrayerRepository>();
  final MosqueRepository _mosqueRepository = MosqueRepository();

  final RxList<Mosque> nearbyMosques = <Mosque>[].obs;
  final RxBool isMosquesLoading = false.obs;

  final RxList<IslamicEvent> todayTimeline = <IslamicEvent>[].obs;

  final Rxn<IslamicEvent> currentEvent = Rxn<IslamicEvent>();
  final Rxn<IslamicEvent> upcomingEvent = Rxn<IslamicEvent>();

  final RxString countdownStr = '00:00:00'.obs;
  final RxString currentRemainingStr = '00:00:00'.obs;
  final RxDouble currentProgress = 0.0.obs;

  final RxMap<String, String> dailyHadith = <String, String>{}.obs;
  final Rxn<DuaModel> dailyDua = Rxn<DuaModel>();

  // Tracking state for the 5 prayers + sunrise
  // Key format: 'fajr', 'sunrise', 'zuhr', etc.
  final RxMap<String, String> prayerTracking = <String, String>{}.obs;

  StorageService get storageService => _storageService;
  String get locationName => _storageService.locationName;

  String get hijriDate => _clockService.hijriDate.value;
  String get gregorianDate => _clockService.gregorianDate.value;
  String get greeting => _clockService.greetingKey.value.tr;

  @override
  void onInit() {
    super.onInit();

    // Load static content
    dailyHadith.value = _repository.getHadithOfTheDay();
    dailyDua.value = _repository.getDuaOfTheDay();

    // Initialize events, mosques, and tracking
    _refreshEvents(DateTime.now());
    _loadTracking();
    loadNearbyMosques();

    // Set up alarm notification schedule
    _scheduleAlarms();

    // React to clock changes
    ever(_clockService.currentTime, (DateTime now) {
      _updateLiveState(now);
      // If we cross midnight (hour 0, minute 0, second 0), regenerate events
      if (now.hour == 0 && now.minute == 0 && now.second == 0) {
        _refreshEvents(now);
        _loadTracking();
        dailyHadith.value = _repository.getHadithOfTheDay();
        dailyDua.value = _repository.getDuaOfTheDay();
      }
    });
  }

  void _refreshEvents(DateTime now) {
    final events = PrayerEngine.generateEventsForDate(
      now,
      latitude: _storageService.latitude,
      longitude: _storageService.longitude,
      method: _storageService.calculationMethod,
      asrMethod: _storageService.asrMethod,
    );
    todayTimeline.assignAll(events);
    _updateLiveState(now);
  }

  void _updateLiveState(DateTime now) {
    if (todayTimeline.isEmpty) return;

    // Combine today's and tomorrow's events for smooth transitions
    final tomorrowDate = now.add(const Duration(days: 1));
    final tomorrowEvents = PrayerEngine.generateEventsForDate(
      tomorrowDate,
      latitude: _storageService.latitude,
      longitude: _storageService.longitude,
      method: _storageService.calculationMethod,
      asrMethod: _storageService.asrMethod,
    );

    final combined = [...todayTimeline, ...tomorrowEvents];

    // Find current active event
    IslamicEvent? active;
    for (final event in combined) {
      if (now.isAfter(event.startTime) && now.isBefore(event.endTime)) {
        active = event;
        break;
      }
    }
    currentEvent.value = active;

    // Find upcoming event
    IslamicEvent? next;
    for (final event in combined) {
      if (event.startTime.isAfter(now)) {
        next = event;
        break;
      }
    }
    upcomingEvent.value = next;

    // Update countdown to upcoming event
    if (next != null) {
      final diff = next.startTime.difference(now);
      countdownStr.value = _formatDuration(diff);
    } else {
      countdownStr.value = '00:00:00';
    }

    // Update remaining time & progress of current event
    if (active != null) {
      final totalDuration = active.endTime.difference(active.startTime);
      final elapsed = now.difference(active.startTime);
      final remaining = active.endTime.difference(now);

      currentRemainingStr.value = _formatDuration(remaining);

      final progress = elapsed.inSeconds / totalDuration.inSeconds;
      currentProgress.value = progress.clamp(0.0, 1.0);
    } else {
      currentRemainingStr.value = '00:00:00';
      currentProgress.value = 0.0;
    }

    // Update statuses on today's timeline for display
    for (final event in todayTimeline) {
      if (event.endTime.isBefore(now)) {
        event.status = PrayerStatus.completed;
      } else if (now.isAfter(event.startTime) && now.isBefore(event.endTime)) {
        event.status = PrayerStatus.current;
      } else {
        event.status = PrayerStatus.upcoming;
      }
    }
    todayTimeline.refresh();
  }

  void _loadTracking() {
    final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final data = _storageService.getTrackingForDate(dateStr);

    final Map<String, String> tracking = {};
    for (final key in ['fajr', 'sunrise', 'zuhr', 'asr', 'maghrib', 'isha']) {
      if (data.containsKey(key)) {
        tracking[key] = data[key];
      } else {
        // Default based on time
        final event = todayTimeline.firstWhereOrNull(
          (e) => e.title.toLowerCase() == key,
        );
        if (event != null && event.endTime.isBefore(DateTime.now())) {
          tracking[key] = 'missed'; // Unchecked past prayers default to missed
        } else {
          tracking[key] = 'upcoming';
        }
      }
    }
    prayerTracking.assignAll(tracking);
  }

  void togglePrayerStatus(String prayerKey) {
    // Only allow toggling if the prayer has started or passed
    final event = todayTimeline.firstWhereOrNull(
      (e) => e.title.toLowerCase() == prayerKey,
    );
    if (event == null || event.startTime.isAfter(DateTime.now())) return;

    final currentStatus = prayerTracking[prayerKey];
    String nextStatus;
    if (currentStatus == 'completed') {
      nextStatus = 'missed';
    } else {
      nextStatus = 'completed';
    }

    prayerTracking[prayerKey] = nextStatus;

    final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final data = Map<String, dynamic>.from(prayerTracking);
    _storageService.saveTrackingForDate(dateStr, data);
  }

  Future<void> _scheduleAlarms() async {
    await _notificationService.schedulePrayerAlarms(
      todayTimeline,
      _storageService.prayerAlarms,
    );
  }

  String _formatDuration(Duration d) {
    final hh = d.inHours.toString().padLeft(2, '0');
    final mm = (d.inMinutes % 60).toString().padLeft(2, '0');
    final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  Future<void> loadNearbyMosques() async {
    isMosquesLoading.value = true;
    try {
      final list = await _mosqueRepository.fetchNearbyMosques(
        latitude: _storageService.latitude,
        longitude: _storageService.longitude,
        locationName: _storageService.locationName,
      );
      nearbyMosques.assignAll(list);
    } catch (e) {
      debugPrint('Error loading mosques: $e');
    } finally {
      isMosquesLoading.value = false;
    }
  }

  void refreshAll() {
    final now = DateTime.now();
    _refreshEvents(now);
    _loadTracking();
    _scheduleAlarms();
    loadNearbyMosques();
  }
}
