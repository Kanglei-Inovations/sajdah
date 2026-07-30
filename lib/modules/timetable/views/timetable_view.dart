import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/timetable_controller.dart';
import '../../../widgets/glass_card.dart';
import '../../../core/theme/app_theme.dart';

import 'manage_timetable_view.dart';

class TimetableView extends GetView<TimetableController> {
  const TimetableView({super.key});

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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // Screen Title with Manage Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'timetable'.tr,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(fontSize: 28),
                    ),
                    GestureDetector(
                      onTap: () => Get.to(() => const ManageTimetableView()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.edit_calendar,
                              color: AppColors.primary,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Manage',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Month Selector Card
                _buildMonthSelector(context),
                const SizedBox(height: 16),

                // Search Bar
                _buildSearchBar(context),
                const SizedBox(height: 16),

                // Timetable Header Label & Interactive Glass Cards List
                Expanded(
                  child: Obx(() {
                    final data = controller.filteredTimetable;
                    if (data.isEmpty) {
                      return const Center(
                        child: Text(
                          'No records found for this query.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 120),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final row = data[index];
                        final date = row['date'] as DateTime;
                        final isToday = row['isToday'] as bool;
                        final today = DateTime.now();
                        final todayStart = DateTime(
                          today.year,
                          today.month,
                          today.day,
                        );
                        final itemStart = DateTime(
                          date.year,
                          date.month,
                          date.day,
                        );
                        final isPast = itemStart.isBefore(todayStart);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          child: GlassCard(
                            borderRadius: 20,
                            border: isToday
                                ? Border.all(color: AppColors.primary, width: 2)
                                : (isPast
                                      ? Border.all(color: Colors.transparent)
                                      : Border.all(
                                          color: AppColors.secondary.withValues(
                                            alpha: 0.3,
                                          ),
                                          width: 1,
                                        )),
                            padding: const EdgeInsets.all(16),
                            child: Opacity(
                              opacity: isPast ? 0.5 : 1.0,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top Card Bar: Day & Date Badge + Today/Upcoming Tag
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isToday
                                                  ? AppColors.primary
                                                  : (isDark
                                                        ? Colors.white
                                                              .withValues(
                                                                alpha: 0.08,
                                                              )
                                                        : AppColors.primary
                                                              .withValues(
                                                                alpha: 0.08,
                                                              )),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              row['dayStr'],
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: isToday
                                                    ? Colors.white
                                                    : (isDark
                                                          ? Colors.white
                                                          : AppColors
                                                                .textLightPrimary),
                                              ),
                                            ),
                                          ),
                                          if (isToday) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary
                                                    .withValues(alpha: 0.2),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: AppColors.primary,
                                                  width: 1,
                                                ),
                                              ),
                                              child: const Text(
                                                'TODAY ⭐️',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w900,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                            ),
                                          ] else if (!isPast) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.secondary
                                                    .withValues(alpha: 0.15),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: const Text(
                                                'UPCOMING',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.secondary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                        'Manipur Timetable',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? AppColors.textDarkSecondary
                                              : AppColors.textLightSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),

                                  // Timetable Items Grid for this Date
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _buildTimePill(
                                        'Sahri',
                                        row['sehri'],
                                        isDark,
                                      ),
                                      _buildTimePill(
                                        'Fajr',
                                        row['fajr'],
                                        isDark,
                                        isObligatory: true,
                                      ),
                                      _buildTimePill(
                                        'Sunrise',
                                        row['sunrise'],
                                        isDark,
                                      ),
                                      _buildTimePill(
                                        'Ishraq',
                                        row['ishraq'],
                                        isDark,
                                      ),
                                      _buildTimePill(
                                        'Numit Yungba',
                                        row['numit_yungba'],
                                        isDark,
                                      ),
                                      _buildTimePill(
                                        'Zuhr',
                                        row['zuhr'],
                                        isDark,
                                        isObligatory: true,
                                      ),
                                      _buildTimePill(
                                        'Asr',
                                        row['asr'],
                                        isDark,
                                        isObligatory: true,
                                      ),
                                      _buildTimePill(
                                        'Makruh',
                                        row['makruh'],
                                        isDark,
                                        isWarning: true,
                                      ),
                                      _buildTimePill(
                                        'Maghrib',
                                        row['maghrib'],
                                        isDark,
                                        isObligatory: true,
                                      ),
                                      _buildTimePill(
                                        'Isha',
                                        row['isha'],
                                        isDark,
                                        isObligatory: true,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimePill(
    String title,
    String? time,
    bool isDark, {
    bool isObligatory = false,
    bool isWarning = false,
  }) {
    Color bg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.04);
    Color textColor = isDark ? Colors.white70 : AppColors.textLightPrimary;

    if (isObligatory) {
      bg = AppColors.primary.withValues(alpha: 0.12);
      textColor = AppColors.primary;
    } else if (isWarning) {
      bg = Colors.orange.withValues(alpha: 0.12);
      textColor = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$title: ',
            style: TextStyle(
              fontSize: 11,
              fontWeight: isObligatory ? FontWeight.bold : FontWeight.normal,
              color: textColor.withValues(alpha: 0.8),
            ),
          ),
          Text(
            time ?? '--:--',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector(BuildContext context) {
    return GlassCard(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 16),
            onPressed: () => controller.changeMonth(-1),
          ),
          Obx(
            () => Text(
              '${controller.monthNames[controller.selectedMonth.value - 1]} ${controller.selectedYear.value}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
            onPressed: () => controller.changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: TextField(
        onChanged: (val) => controller.searchQuery.value = val,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Search by day, date (e.g. 15, Fri)...',
          hintStyle: TextStyle(
            color: isDark
                ? AppColors.textDarkSecondary.withValues(alpha: 0.5)
                : AppColors.textLightSecondary.withValues(alpha: 0.5),
            fontSize: 14,
          ),
          icon: Icon(
            Icons.search,
            color: isDark
                ? AppColors.textDarkSecondary
                : AppColors.textLightSecondary,
            size: 20,
          ),
        ),
        style: TextStyle(
          color: isDark ? Colors.white : AppColors.textLightPrimary,
          fontSize: 15,
        ),
      ),
    );
  }
}
