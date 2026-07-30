import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/dua_controller.dart';
import '../../../widgets/glass_card.dart';
import '../../../core/theme/app_theme.dart';

class DuaView extends GetView<DuaController> {
  const DuaView({super.key});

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
                // Title
                Text(
                  'dua'.tr,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 16),

                // Search Bar
                _buildSearchBar(context),
                const SizedBox(height: 16),

                // Horizontal Categories Scroll
                _buildCategoriesList(context),
                const SizedBox(height: 16),

                // Duas List View
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 120),
                    child: Obx(() {
                      final list = controller.filteredDuas;
                      if (list.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                '🤷‍♂️',
                                style: TextStyle(fontSize: 48),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                controller.selectedCategory.value == 'favorites'
                                    ? 'No favorite Duas yet. Tap the star icon on any Dua!'
                                    : 'No Duas match your search query.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.textDarkSecondary
                                      : AppColors.textLightSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final dua = list[index];
                          final bookmarked = controller.isBookmarked(dua.id);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: GlassCard(
                              borderRadius: 24,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top Header: Title & Bookmark Star
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          dua.title,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? AppColors.secondary
                                                : AppColors.primary,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          bookmarked
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: AppColors.secondary,
                                          size: 24,
                                        ),
                                        onPressed: () =>
                                            controller.toggleBookmark(dua.id),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  // Arabic text
                                  Container(
                                    width: double.infinity,
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      dua.arabic,
                                      textAlign: TextAlign.right,
                                      style: AppTheme.arabicStyle(
                                        fontSize: 24,
                                        color: isDark
                                            ? Colors.white
                                            : AppColors.textLightPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  // Transliteration
                                  Text(
                                    dua.transliteration,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontStyle: FontStyle.italic,
                                      color: isDark
                                          ? AppColors.textDarkSecondary
                                          : AppColors.textLightSecondary,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  // English Translation
                                  Text(
                                    dua.translation,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: isDark
                                          ? Colors.white70
                                          : AppColors.textLightPrimary,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // Reference Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.05)
                                          : AppColors.primary.withValues(
                                              alpha: 0.06,
                                            ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Ref: ${dua.reference}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? AppColors.textDarkSecondary
                                            : AppColors.textLightSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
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
          hintText: 'search_dua'.tr,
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

  Widget _buildCategoriesList(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: controller.categories.length,
        itemBuilder: (context, index) {
          final cat = controller.categories[index];
          return Obx(() {
            final isSelected = controller.selectedCategory.value == cat['key'];
            return GestureDetector(
              onTap: () => controller.selectedCategory.value = cat['key']!,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : Colors.black.withValues(alpha: 0.03)),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : (isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.black.withValues(alpha: 0.08)),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(cat['icon']!, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      cat['label']!.tr,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.textLightPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }
}

extension ColorsExtension on Colors {
  static Color get whitee70 => Colors.white70;
}
