import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/live_event_controller.dart';
import '../../../widgets/glass_card.dart';
import '../../../core/theme/app_theme.dart';

class LiveEventView extends GetView<LiveEventController> {
  const LiveEventView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, String>> mockEvents = [
      {
        'title': 'Makkah Live',
        'desc': '24/7 Live video feed from Masjid al-Haram, Kaaba.',
        'icon': '🕋',
      },
      {
        'title': 'Madinah Live',
        'desc': '24/7 Live video feed from Al-Masjid an-Nabawi.',
        'icon': '🕌',
      },
      {
        'title': 'Ramadan Live',
        'desc':
            'Special live coverage of Taraweeh prayers and Quran recitations.',
        'icon': '🌙',
      },
      {
        'title': 'Hajj Live Broadcast',
        'desc': 'Live updates and proceedings from Arafat and Mina.',
        'icon': '🐫',
      },
      {
        'title': 'Islamic Conferences',
        'desc':
            'Stream global talks and educational lectures offline or online.',
        'icon': '🎤',
      },
    ];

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
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // Title
                Text(
                  'live'.tr,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 16),

                // Illustration Banner Card
                _buildBannerCard(context),
                const SizedBox(height: 24),

                // Sub-heading
                Text(
                  'Upcoming Channels',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 12),

                // Stream List
                Container(
                  margin: const EdgeInsets.only(bottom: 120),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: mockEvents.length,
                    itemBuilder: (context, index) {
                      final item = mockEvents[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        child: GlassCard(
                          borderRadius: 20,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.04)
                                      : AppColors.primary.withValues(
                                          alpha: 0.06,
                                        ),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    item['icon']!,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item['title']!,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.secondary
                                                .withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: const Text(
                                            'STUB',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.secondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item['desc']!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark
                                            ? AppColors.textDarkSecondary
                                            : AppColors.textLightSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      borderRadius: 24,
      padding: EdgeInsets.zero,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [
                AppColors.primary.withValues(alpha: 0.15),
                AppColors.cardDark.withValues(alpha: 0.2),
              ]
            : [
                AppColors.primary.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.6),
              ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('📺', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      'COMING SOON',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: isDark ? AppColors.secondary : AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Live Islamic Events',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Broadcast live prayer feeds, lectures, and holy site streams directly inside Sajdah.',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textLightSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  child: const Text(
                    'Get Notified',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          // Silhouette placeholder decoration at the right bottom
          Positioned(
            bottom: -20,
            right: -20,
            child: Opacity(
              opacity: 0.12,
              child: Text(
                '🕌',
                style: TextStyle(
                  fontSize: 130,
                  color: isDark ? Colors.white : AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
