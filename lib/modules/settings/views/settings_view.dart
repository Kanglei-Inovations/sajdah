import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../widgets/glass_card.dart';
import '../../../core/theme/app_theme.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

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
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // Title
                Text(
                  'settings'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 16),

                // SECTION 1: General Settings (Lang, Theme, Location)
                _buildSectionHeader(context, 'General Settings', '⚙️'),
                const SizedBox(height: 12),
                _buildGeneralSettingsCard(context),
                const SizedBox(height: 24),

                // SECTION 2: Calculation Settings
                _buildSectionHeader(context, 'Calculation Options', '🧮'),
                const SizedBox(height: 12),
                _buildCalculationSettingsCard(context),
                const SizedBox(height: 24),

                // SECTION 3: Notification Alarms
                _buildSectionHeader(context, 'Prayer Notifications', '🔔'),
                const SizedBox(height: 12),
                _buildNotificationSettingsCard(context),
                const SizedBox(height: 24),

                // SECTION 4: About
                _buildSectionHeader(context, 'About Sajdah', '🕌'),
                const SizedBox(height: 12),
                _buildAboutCard(context),
                const SizedBox(height: 120), // Clear navigation bar
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, String emoji) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.secondary : AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildGeneralSettingsCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          // Language selector
          Obx(() => _buildDropdownRow<String>(
                context: context,
                title: 'language'.tr,
                value: controller.selectedLanguage.value,
                items: controller.languages.map((l) {
                  return DropdownMenuItem<String>(
                    value: l['code'],
                    child: Text(l['name']!),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) controller.changeLanguage(val);
                },
              )),
          const Divider(indent: 16, endIndent: 16, height: 1),
          // Theme selector
          Obx(() => _buildDropdownRow<String>(
                context: context,
                title: 'Theme Mode',
                value: controller.selectedTheme.value,
                items: controller.themes.map((t) {
                  return DropdownMenuItem<String>(
                    value: t,
                    child: Text(t.capitalizeFirst!),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) controller.changeTheme(val);
                },
              )),
          const Divider(indent: 16, endIndent: 16, height: 1),
          // Location Selector
          Obx(() {
            final activeLocName = controller.selectedLocationName.value;
            final activeLoc = controller.locations.firstWhere(
              (l) => l['name'] == activeLocName,
              orElse: () => controller.locations.first,
            );
            return _buildDropdownRow<Map<String, dynamic>>(
              context: context,
              title: 'location'.tr,
              value: activeLoc,
              items: controller.locations.map((loc) {
                return DropdownMenuItem<Map<String, dynamic>>(
                  value: loc,
                  child: Text(loc['name']!),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) controller.changeLocation(val);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCalculationSettingsCard(BuildContext context) {
    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          // Calc method
          Obx(() => _buildDropdownRow<String>(
                context: context,
                title: 'calc_method'.tr,
                value: controller.selectedCalcMethod.value,
                items: controller.calcMethods.map((m) {
                  return DropdownMenuItem<String>(
                    value: m,
                    child: Text(m),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) controller.changeCalcMethod(val);
                },
              )),
          const Divider(indent: 16, endIndent: 16, height: 1),
          // Asr Shadow
          Obx(() => _buildDropdownRow<String>(
                context: context,
                title: 'Asr Shadow Rule',
                value: controller.selectedAsrMethod.value,
                items: controller.asrMethods.map((m) {
                  return DropdownMenuItem<String>(
                    value: m,
                    child: Text(m == 'Hanafi' ? 'Hanafi (Double Shadow)' : 'Shafi/Standard (Single Shadow)'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) controller.changeAsrMethod(val);
                },
              )),
        ],
      ),
    );
  }

  Widget _buildNotificationSettingsCard(BuildContext context) {
    final prayers = ['Fajr', 'Zuhr', 'Asr', 'Maghrib', 'Isha'];
    final offsetOptions = [
      {'label': 'On Time', 'value': 0},
      {'label': '5 min before', 'value': -5},
      {'label': '15 min before', 'value': -15},
      {'label': 'Silent', 'value': -999},
    ];

    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: List.generate(prayers.length, (index) {
          final prayer = prayers[index];
          final key = prayer.toLowerCase();

          return Obx(() {
            final activeOffset = controller.alarms[key] ?? 0;
            return Column(
              children: [
                _buildDropdownRow<int>(
                  context: context,
                  title: '$prayer Notification',
                  value: activeOffset,
                  items: offsetOptions.map((opt) {
                    return DropdownMenuItem<int>(
                      value: opt['value'] as int,
                      child: Text(opt['label'] as String),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      controller.changeAlarmOffset(key, val);
                    }
                  },
                ),
                if (index < prayers.length - 1)
                  const Divider(indent: 16, endIndent: 16, height: 1),
              ],
            );
          });
        }),
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🕌', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Text(
                'Sajdah',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Version 1.0.0 (Offline-First)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Every Prayer, Every Moment, Every Sajdah. Sajdah is a beautifully designed, premium Islamic companion. All calculations run locally on your device without transmitting data.',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : AppColors.textLightPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Privacy Policy', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Share App', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildDropdownRow<T>({
    required BuildContext context,
    required String title,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.textLightPrimary,
              ),
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              items: items,
              onChanged: onChanged,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
                size: 20,
              ),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
              dropdownColor: isDark ? AppColors.cardDark : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
