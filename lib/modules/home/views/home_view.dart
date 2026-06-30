import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120), // Bottom padding to clear the floating bottom nav bar
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Header: Greeting, Location, Gregorian & Hijri Dates
                _buildHeader(context),
                const SizedBox(height: 24),

                // 2. Upcoming Event Hero Card (Glass Centerpiece)
                Obx(() {
                  final nextEvent = controller.upcomingEvent.value;
                  final eventTitle = nextEvent != null ? '${nextEvent.title} Prayer' : 'No Event';
                  final eventTime = nextEvent != null
                      ? TimeOfDay.fromDateTime(nextEvent.startTime).format(context)
                      : '--:--';
                  final countdown = controller.countdownStr.value;
                  final progress = controller.currentProgress.value;
                  return GlassHeroCard(
                    title: eventTitle,
                    timeString: eventTime,
                    countdown: countdown,
                    progress: progress,
                  );
                }),
                const SizedBox(height: 24),

                // 3. Current Prayer status strip
                _buildCurrentPrayerStrip(context),
                const SizedBox(height: 24),

                // 4. Prayer Timeline (Horizontal cards showing status)
                Text(
                  'todays_prayer'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 12),
                _buildHorizontalTimeline(context),
                const SizedBox(height: 24),

                // 5. Today's Full Timetable Grid
                Text(
                  'timetable'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 12),
                _buildTodayTimetableGrid(context),
                const SizedBox(height: 24),

                // 6. Hadith of the Day Card
                _buildDailyHadithCard(context),
                const SizedBox(height: 24),

                // 7. Daily Dua Card
                _buildDailyDuaCard(context),
                const SizedBox(height: 24),

                // 8. Qibla Direction Placeholder Card
                _buildQiblaCard(context),
                const SizedBox(height: 24),

                // 9. Nearby Mosque Section (Coming Soon)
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
            Obx(() => Text(
                  controller.greeting,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                )),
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
                        color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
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
            Obx(() => Text(
                  controller.hijriDate,
                  style: AppTheme.arabicStyle(
                    fontSize: 14,
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                )),
            Obx(() => Text(
                  controller.gregorianDate.split(',')[1].trim(), // Day Month Year
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
                      ),
                )),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrentPrayerStrip(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() {
      final active = controller.currentEvent.value;
      if (active == null) return const SizedBox();
      final formattedStart = TimeOfDay.fromDateTime(active.startTime).format(context);
      
      return GlassCard(
        borderRadius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'current_prayer'.tr,
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.5,
                    color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      active.title.tr,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• $formattedStart',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'remaining'.tr,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  controller.currentRemainingStr.value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildHorizontalTimeline(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Obx(() {
        // Find Fajr, Sunrise, Zuhr, Asr, Maghrib, Isha from timeline
        final keys = ['fajr', 'sunrise', 'zuhr', 'asr', 'maghrib', 'isha'];
        final timelineEvents = controller.todayTimeline
            .where((e) => keys.contains(e.title.toLowerCase()))
            .toList();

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
              status: event.status == PrayerStatus.current ? 'current' : trackingStatus,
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
      final items = controller.todayTimeline;
      if (items.isEmpty) return const SizedBox();

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          mainAxisExtent: 68,
        ),
        itemBuilder: (context, index) {
          final event = items[index];
          final formattedTime = TimeOfDay.fromDateTime(event.startTime).format(context);
          final isCurrent = event.status == PrayerStatus.current;
          
          return GlassCard(
            borderRadius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: isCurrent 
                ? Border.all(color: AppColors.secondary.withOpacity(0.8), width: 1.5)
                : null,
            gradient: isCurrent 
                ? LinearGradient(colors: [AppColors.secondary.withOpacity(0.08), AppColors.secondary.withOpacity(0.08)])
                : null,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isCurrent 
                        ? AppColors.secondary.withOpacity(0.2) 
                        : (isDark ? Colors.white.withOpacity(0.05) : AppColors.primary.withOpacity(0.05)),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    event.icon,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        event.title.tr,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isCurrent 
                              ? AppColors.secondary 
                              : (isDark ? Colors.white : AppColors.textLightPrimary),
                        ),
                      ),
                      Text(
                        formattedTime,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildDailyHadithCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Obx(() {
      final hadith = controller.dailyHadith;
      if (hadith.isEmpty) return const SizedBox();

      return GlassCard(
        borderRadius: 24,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('📚', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  'daily_hadith'.tr,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.secondary : AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Arabic Text
            Container(
              width: double.infinity,
              alignment: Alignment.centerRight,
              child: Text(
                hadith['arabic'] ?? '',
                textAlign: TextAlign.right,
                style: AppTheme.arabicStyle(
                  fontSize: 18,
                  color: isDark ? Colors.white.withOpacity(0.9) : AppColors.textLightPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // English translation
            Text(
              '"${hadith['english'] ?? ''}"',
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.white70 : AppColors.textLightPrimary.withOpacity(0.9),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            // Reference
            Text(
              '— ${hadith['reference'] ?? ''}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildDailyDuaCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      final dua = controller.dailyDua.value;
      if (dua == null) return const SizedBox();

      return GlassCard(
        borderRadius: 24,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🤲', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  'daily_dua'.tr,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.secondary : AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Arabic text
            Container(
              width: double.infinity,
              alignment: Alignment.centerRight,
              child: Text(
                dua.arabic,
                textAlign: TextAlign.right,
                style: AppTheme.arabicStyle(
                  fontSize: 20,
                  color: isDark ? Colors.white.withOpacity(0.9) : AppColors.textLightPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Transliteration
            Text(
              dua.transliteration,
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
              ),
            ),
            const SizedBox(height: 8),
            // Translation
            Text(
              dua.translation,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : AppColors.textLightPrimary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            // Reference
            Text(
              '— ${dua.reference}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildQiblaCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🧭 Qibla Finder',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textLightPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Find the exact Kaaba direction from your location. Dynamic compass coming soon.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Cute static compass layout placeholder
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : AppColors.primary.withOpacity(0.05),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.secondary.withOpacity(0.5), width: 1.5),
            ),
            child: Center(
              child: Transform.rotate(
                angle: -0.4, // Tilt angle
                child: const Text('🧭', style: TextStyle(fontSize: 32)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyMosqueSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'nearby_mosque'.tr,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 12),
        GlassCard(
          borderRadius: 20,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Text('📍', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'coming_soon'.tr,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.secondary : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Integration with Google Maps API to show the nearest mosques around you.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
