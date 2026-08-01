import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/home_controller.dart';
import '../../../widgets/glass_card.dart';
import '../../../widgets/glass_hero_card.dart';
import '../../../widgets/glowing_prayer_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/islamic_event.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [AppColors.bgDark, const Color(0xFF0C1411)]
                : [AppColors.bgLight, const Color(0xFFE8ECE7)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              20,
              16,
              20,
              120,
            ), // Bottom padding to clear the floating bottom nav bar
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Header: Greeting, Location, Gregorian & Hijri Dates
                _buildHeader(context),
                const SizedBox(height: 24),

                // 2. Combined Hero Centerpiece (Upcoming Event + Current Active Prayer Strip)
                Obx(() {
                  final nextEvent = controller.upcomingEvent.value;
                  final eventTitle = nextEvent != null
                      ? '${nextEvent.title} Prayer'
                      : 'No Event';
                  final eventTime = nextEvent != null
                      ? TimeOfDay.fromDateTime(
                          nextEvent.startTime,
                        ).format(context)
                      : '--:--';
                  final countdown = controller.countdownStr.value;
                  final progress = controller.currentProgress.value;

                  final active = controller.currentEvent.value;
                  final currentTitle = active?.title.tr;
                  final currentTime = active != null
                      ? TimeOfDay.fromDateTime(active.startTime).format(context)
                      : null;
                  final currentRemaining = controller.currentRemainingStr.value;

                  return GlassHeroCard(
                    title: eventTitle,
                    timeString: eventTime,
                    countdown: countdown,
                    progress: progress,
                    currentTitle: currentTitle,
                    currentTime: currentTime,
                    currentRemaining: currentRemaining,
                  );
                }),
                const SizedBox(height: 24),

                // 4. Prayer Timeline (Horizontal cards showing status)
                Text(
                  'todays_prayer'.tr,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 12),
                _buildHorizontalTimeline(context),
                const SizedBox(height: 24),

                // 5. Today's Full Timetable Grid with Navigation Arrow >
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'timetable'.tr,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(fontSize: 20),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      onPressed: () => Get.toNamed('/timetable'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTodayTimetableGrid(context),
                const SizedBox(height: 12),

                // 6. Nearby Mosque Section
                _buildNearbyMosqueSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Arabic Greeting
            Text(
              'السلام عليكم',
              style: AppTheme.arabicStyle(
                fontSize: 22,
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            // Dynamic English greeting
            Obx(
              () => Text(
                controller.greeting,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Location
            Row(
              children: [
                const Text('📍', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 4),
                Text(
                  controller.locationName,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textLightSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        // Date Pill
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Obx(
              () => Text(
                controller.hijriDate,
                style: AppTheme.arabicStyle(
                  fontSize: 14,
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Obx(
              () => Text(
                controller.gregorianDate.split(',')[1].trim(), // Day Month Year
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textLightSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHorizontalTimeline(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Obx(() {
        // Filter timeline to include only current or upcoming events
        final keys = ['fajr', 'sunrise', 'zuhr', 'asr', 'maghrib', 'isha'];
        final timelineEvents = controller.todayTimeline
            .where((e) => keys.contains(e.title.toLowerCase()))
            .where(
              (e) =>
                  e.status == PrayerStatus.current ||
                  e.status == PrayerStatus.upcoming ||
                  e.startTime.isAfter(DateTime.now()),
            )
            .toList();

        if (timelineEvents.isEmpty) {
          return const Center(
            child: Text(
              'All obligatory prayers completed for today 🎉',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: timelineEvents.length,
          itemBuilder: (context, index) {
            final event = timelineEvents[index];
            final key = event.title.toLowerCase();
            final trackingStatus = controller.prayerTracking[key] ?? 'upcoming';

            return GlowingPrayerCard(
              title: event.title.tr,
              time: event.startTime,
              status: event.status == PrayerStatus.current
                  ? 'current'
                  : trackingStatus,
              onTap: () => controller.togglePrayerStatus(key),
            );
          },
        );
      }),
    );
  }

  Widget _buildTodayTimetableGrid(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      controller.todayTimeline.length;

      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      final manualMap =
          controller.storageService.getManualTimesForDate(dateStr) ?? {};

      DateTime? parseTime(String? timeStr) {
        if (timeStr == null || timeStr == '--:--') return null;
        try {
          var clean = timeStr.trim().replaceAllMapped(
            RegExp(r'^(\d{1,2})\.(\d{2})(\s*(?:AM|PM|am|pm))?$'),
            (m) => '${m[1]}:${m[2]}${m[3] ?? ""}',
          );
          final match = RegExp(
            r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$',
            caseSensitive: false,
          ).firstMatch(clean);
          if (match != null) {
            int h = int.parse(match.group(1)!);
            int m = int.parse(match.group(2)!);
            final ampm = match.group(3)?.toUpperCase();
            if (ampm == 'PM' && h < 12) h += 12;
            if (ampm == 'AM' && h == 12) h = 0;
            return DateTime(now.year, now.month, now.day, h, m);
          }
        } catch (_) {}
        return null;
      }

      final rawItems = [
        {
          'title': 'Sahri Loishinba',
          'icon': '🌙',
          'time': manualMap['sehri'] ?? '--:--',
        },
        {
          'title': 'Fajar Namaz',
          'icon': '🕌',
          'time': manualMap['fajr'] ?? '--:--',
        },
        {
          'title': 'Numit Thokpa',
          'icon': '🌅',
          'time': manualMap['sunrise'] ?? '--:--',
        },
        {
          'title': 'Ishraq Namaz',
          'icon': '☀️',
          'time': manualMap['ishraq'] ?? '--:--',
        },
        {
          'title': 'Numit Yungba',
          'icon': '🌞',
          'time': manualMap['numit_yungba'] ?? '--:--',
        },
        {
          'title': 'Zuhar Namaz',
          'icon': '🕌',
          'time': manualMap['zuhr'] ?? '--:--',
        },
        {
          'title': 'Asar Namaz',
          'icon': '🕌',
          'time': manualMap['asr'] ?? '--:--',
        },
        {
          'title': 'Makruh Matam',
          'icon': '⚠️',
          'time': manualMap['makruh'] ?? '--:--',
        },
        {
          'title': 'Maghrib Namaz Iftar',
          'icon': '🌇',
          'time': manualMap['maghrib'] ?? '--:--',
        },
        {
          'title': 'Esha Namaz',
          'icon': '🕌',
          'time': manualMap['isha'] ?? '--:--',
        },
      ];

      // Sort items into active/upcoming first, and passed items last
      final upcomingOrCurrentItems = <Map<String, dynamic>>[];
      final passedItems = <Map<String, dynamic>>[];

      for (final item in rawItems) {
        final t = parseTime(item['time'] as String);
        bool isPast = false;
        if (t != null) {
          final diff = now.difference(t).inMinutes;
          if (diff >= 45) {
            isPast = true;
          }
        }
        if (isPast) {
          passedItems.add(item);
        } else {
          upcomingOrCurrentItems.add(item);
        }
      }

      final items = [...upcomingOrCurrentItems, ...passedItems];

      final double gridHeight =
          ((items.length / 2).ceil()) * (74.0 + 10.0) - 10.0;

      return SizedBox(
        height: gridHeight,
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 74,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            final t = parseTime(item['time'] as String);

            bool isPast = false;
            bool isCurrent = false;

            if (t != null) {
              final diff = now.difference(t).inMinutes;
              if (diff >= 45) {
                isPast = true;
              } else if (diff >= 0 && diff < 45) {
                isCurrent = true;
              }
            }

            final cardBorder = isCurrent
                ? Border.all(color: AppColors.primary, width: 1.5)
                : (isPast
                      ? Border.all(color: Colors.transparent)
                      : Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.3),
                          width: 1,
                        ));

            final cardOpacity = isPast ? 0.45 : 1.0;

            return Opacity(
              opacity: cardOpacity,
              child: GlassCard(
                borderRadius: 16,
                border: cardBorder,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : (isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : AppColors.primary.withValues(alpha: 0.05)),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        item['icon'] as String,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item['title'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isCurrent
                                    ? FontWeight.w900
                                    : FontWeight.bold,
                                color: isCurrent
                                    ? AppColors.primary
                                    : (isDark
                                          ? Colors.white
                                          : AppColors.textLightPrimary),
                              ),
                            ),
                            Text(
                              item['time'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isCurrent
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isCurrent
                                    ? AppColors.primary
                                    : (isDark
                                          ? AppColors.textDarkSecondary
                                          : AppColors.textLightSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildNearbyMosqueSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'nearby_mosque'.tr,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontSize: 20),
            ),
            IconButton(
              icon: const Icon(
                Icons.refresh,
                size: 20,
                color: AppColors.primary,
              ),
              onPressed: () => controller.loadNearbyMosques(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.isMosquesLoading.value) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }

          final mosques = controller.nearbyMosques;
          if (mosques.isEmpty) {
            return GlassCard(
              borderRadius: 20,
              padding: const EdgeInsets.all(20),
              child: const Row(
                children: [
                  Text('📍', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'No nearby mosques found. Try expanding location radius.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: mosques.length,
            itemBuilder: (context, index) {
              final mosque = mosques[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : AppColors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Text('🕌', style: TextStyle(fontSize: 24)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mosque.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textLightPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              mosque.address,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textLightSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                if (mosque.rating != null) ...[
                                  const Icon(
                                    Icons.star,
                                    size: 14,
                                    color: Colors.amber,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${mosque.rating}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white70
                                          : AppColors.textLightPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Icon(
                                  Icons.near_me,
                                  size: 13,
                                  color: AppColors.secondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${mosque.distanceKm.toStringAsFixed(1)} km away',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Direction Navigation Button
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.directions,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        onPressed: () async {
                          final Uri googleMapsUrl = Uri.parse(
                            'https://www.google.com/maps/dir/?api=1&destination=${mosque.latitude},${mosque.longitude}&destination_place_id=${mosque.placeId}',
                          );
                          if (await canLaunchUrl(googleMapsUrl)) {
                            await launchUrl(
                              googleMapsUrl,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ],
    );
  }
}
