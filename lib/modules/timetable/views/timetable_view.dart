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
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28),
                    ),
                    GestureDetector(
                      onTap: () => Get.to(() => const ManageTimetableView()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.edit_calendar, color: AppColors.primary, size: 16),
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

                // Timetable Header Label & Grid Table
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 120), // Leave space for bottom nav
                    child: GlassCard(
                      borderRadius: 24,
                      padding: EdgeInsets.zero,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Obx(() {
                          final data = controller.filteredTimetable;
                          if (data.isEmpty) {
                            return const Center(
                              child: Text('No records found for this query.'),
                            );
                          }

                          return SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            physics: const BouncingScrollPhysics(),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: DataTable(
                                horizontalMargin: 16,
                                columnSpacing: 22,
                                headingRowColor: MaterialStateProperty.resolveWith(
                                  (states) => isDark 
                                      ? Colors.white.withOpacity(0.04) 
                                      : Colors.black.withOpacity(0.02),
                                ),
                                columns: [
                                  DataColumn(label: Text('Date', style: _headerStyle(isDark))),
                                  DataColumn(label: Text('Sehri', style: _headerStyle(isDark))),
                                  DataColumn(label: Text('Fajr', style: _headerStyle(isDark))),
                                  DataColumn(label: Text('Sunrise', style: _headerStyle(isDark))),
                                  DataColumn(label: Text('Zuhr', style: _headerStyle(isDark))),
                                  DataColumn(label: Text('Asr', style: _headerStyle(isDark))),
                                  DataColumn(label: Text('Maghrib', style: _headerStyle(isDark))),
                                  DataColumn(label: Text('Isha', style: _headerStyle(isDark))),
                                ],
                                rows: List.generate(data.length, (index) {
                                  final row = data[index];
                                  final isToday = row['isToday'] as bool;
                                  
                                  return DataRow(
                                    color: MaterialStateProperty.resolveWith((states) {
                                      if (isToday) {
                                        return AppColors.primary.withOpacity(0.2);
                                      }
                                      return Colors.transparent;
                                    }),
                                    cells: [
                                      DataCell(Text(
                                        row['dayStr'], 
                                        style: _cellStyle(isToday, isDark, isBold: true),
                                      )),
                                      DataCell(Text(row['sehri'], style: _cellStyle(isToday, isDark))),
                                      DataCell(Text(row['fajr'], style: _cellStyle(isToday, isDark))),
                                      DataCell(Text(row['sunrise'], style: _cellStyle(isToday, isDark))),
                                      DataCell(Text(row['zuhr'], style: _cellStyle(isToday, isDark))),
                                      DataCell(Text(row['asr'], style: _cellStyle(isToday, isDark))),
                                      DataCell(Text(row['maghrib'], style: _cellStyle(isToday, isDark))),
                                      DataCell(Text(row['isha'], style: _cellStyle(isToday, isDark))),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
          Obx(() => Text(
                '${controller.monthNames[controller.selectedMonth.value - 1]} ${controller.selectedYear.value}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              )),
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
            color: isDark ? AppColors.textDarkSecondary.withOpacity(0.5) : AppColors.textLightSecondary.withOpacity(0.5),
            fontSize: 14,
          ),
          icon: Icon(
            Icons.search,
            color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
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

  TextStyle _headerStyle(bool isDark) {
    return TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 13,
      color: isDark ? Colors.white : AppColors.textLightPrimary,
    );
  }

  TextStyle _cellStyle(bool isToday, bool isDark, {bool isBold = false}) {
    Color? color;
    if (isToday) {
      color = AppColors.primary;
    } else {
      color = isDark ? Colors.white70 : AppColors.textLightPrimary;
    }
    return TextStyle(
      fontSize: 13,
      fontWeight: (isToday || isBold) ? FontWeight.bold : FontWeight.normal,
      color: color,
    );
  }
}
