import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/timetable_controller.dart';
import '../../../widgets/glass_card.dart';
import '../../../core/theme/app_theme.dart';

class ManageTimetableView extends GetView<TimetableController> {
  const ManageTimetableView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Timetable',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      extendBodyBehindAppBar: true,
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                _buildMonthSelector(context),
                const SizedBox(height: 16),

                // OCR & Paste Import Panel
                _buildImportPanel(context),
                const SizedBox(height: 16),

                // Preview panel if scanned data is waiting to be saved
                Obx(() {
                  if (controller.tempScannedTimetable.isNotEmpty) {
                    return _buildScannedPreviewPanel(context);
                  }
                  return const SizedBox.shrink();
                }),

                // Title for Manual List
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Days in Month',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white
                              : AppColors.textLightPrimary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showClearConfirmationDialog(context),
                        icon: const Icon(
                          Icons.refresh,
                          size: 16,
                          color: Colors.redAccent,
                        ),
                        label: const Text(
                          'Clear Month Override',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // List of Days
                Expanded(
                  child: Obx(() {
                    final data = controller.monthlyTimetable;
                    if (data.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final dayData = data[index];
                        final date = dayData['date'] as DateTime;
                        final isManual = dayData['isManual'] as bool;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: GlassCard(
                            borderRadius: 16,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                // Date Column
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      DateFormat('dd').format(date),
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : AppColors.textLightPrimary,
                                      ),
                                    ),
                                    Text(
                                      DateFormat('EEE').format(date),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark
                                            ? AppColors.textDarkSecondary
                                            : AppColors.textLightSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 16),
                                const VerticalDivider(width: 1, thickness: 1),
                                const SizedBox(width: 16),

                                // Times Display
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [_buildStatusBadge(isManual)],
                                      ),
                                      const SizedBox(height: 6),
                                      SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: [
                                            _buildTimeChip(
                                              'Sehri',
                                              dayData['sehri'],
                                              isDark,
                                            ),
                                            _buildTimeChip(
                                              'Fajr',
                                              dayData['fajr'],
                                              isDark,
                                            ),
                                            _buildTimeChip(
                                              'Sunrise',
                                              dayData['sunrise'],
                                              isDark,
                                            ),
                                            _buildTimeChip(
                                              'Zuhr',
                                              dayData['zuhr'],
                                              isDark,
                                            ),
                                            _buildTimeChip(
                                              'Asr',
                                              dayData['asr'],
                                              isDark,
                                            ),
                                            _buildTimeChip(
                                              'Maghrib',
                                              dayData['maghrib'],
                                              isDark,
                                            ),
                                            _buildTimeChip(
                                              'Isha',
                                              dayData['isha'],
                                              isDark,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Edit Action
                                IconButton(
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.primary.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                                  onPressed: () =>
                                      _openEditDialog(context, date, dayData),
                                ),
                              ],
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

  Widget _buildStatusBadge(bool isManual) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isManual
            ? Colors.orange.withValues(alpha: 0.15)
            : AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isManual
              ? Colors.orange.withValues(alpha: 0.4)
              : AppColors.primary.withValues(alpha: 0.3),
          width: 0.8,
        ),
      ),
      child: Text(
        isManual ? 'Manual Override' : 'Calculated (Default)',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isManual ? Colors.orange : AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildTimeChip(String label, String time, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.black.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 8, color: Colors.grey)),
          Text(
            time,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.8)
                  : AppColors.textLightPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector(BuildContext context) {
    return GlassCard(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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

  Widget _buildImportPanel(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Import / OCR Timetable Scanner',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDark ? AppColors.secondary : AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Upload or photograph a prayer timetable. The system will auto-detect and populate prayer times for this month.',
            style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.3),
          ),
          const SizedBox(height: 12),
          Obx(() {
            if (controller.isOcrLoading.value) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 10),
                      Text(
                        'Running OCR & parsing times...',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        controller.scanTimetableImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 16),
                    label: const Text(
                      'Pick Image',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        controller.scanTimetableImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined, size: 16),
                    label: const Text(
                      'Take Photo',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _openPasteTextDialog(context),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.paste_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildScannedPreviewPanel(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final int count = controller.tempScannedTimetable.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        borderRadius: 20,
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.6),
          width: 1.5,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: Colors.orange,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Detected $count records',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => controller.tempScannedTimetable.clear(),
                  child: const Text(
                    'Discard',
                    style: TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Below is a preview of detected times. Tap Save to apply to your calendar.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: isDark ? Colors.black26 : Colors.white24,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(8),
                children: controller.tempScannedTimetable.entries.map((entry) {
                  final date = DateTime.parse(entry.key);
                  final times = entry.value;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('dd EEE').format(date),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Fajr: ${times['fajr']} | Zuhr: ${times['zuhr']} | Maghrib: ${times['maghrib']} | Isha: ${times['isha']}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => controller.saveScannedTimetable(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Confirm & Save Timetable',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openEditDialog(
    BuildContext context,
    DateTime date,
    Map<String, dynamic> dayData,
  ) {
    final formKey = GlobalKey<FormState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final controllers = {
      'sehri': TextEditingController(text: dayData['sehri']),
      'fajr': TextEditingController(text: dayData['fajr']),
      'sunrise': TextEditingController(text: dayData['sunrise']),
      'zuhr': TextEditingController(text: dayData['zuhr']),
      'asr': TextEditingController(text: dayData['asr']),
      'maghrib': TextEditingController(text: dayData['maghrib']),
      'isha': TextEditingController(text: dayData['isha']),
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Edit Prayer Times - ${DateFormat('dd MMM yyyy').format(date)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ensure times are in "hh:mm AM/PM" or military "HH:mm" format.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // Text Fields
                  _buildTimeInputRow('Sehri Ends', controllers['sehri']!),
                  _buildTimeInputRow('Fajr Time', controllers['fajr']!),
                  _buildTimeInputRow('Sunrise', controllers['sunrise']!),
                  _buildTimeInputRow('Zuhr Time', controllers['zuhr']!),
                  _buildTimeInputRow('Asr Time', controllers['asr']!),
                  _buildTimeInputRow('Maghrib Time', controllers['maghrib']!),
                  _buildTimeInputRow('Isha Time', controllers['isha']!),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final times = {
                                'sehri': controllers['sehri']!.text,
                                'fajr': controllers['fajr']!.text,
                                'sunrise': controllers['sunrise']!.text,
                                'zuhr': controllers['zuhr']!.text,
                                'asr': controllers['asr']!.text,
                                'maghrib': controllers['maghrib']!.text,
                                'isha': controllers['isha']!.text,
                              };
                              final dateStr = DateFormat(
                                'yyyy-MM-dd',
                              ).format(date);
                              controller.saveManualDay(dateStr, times);
                              Navigator.pop(context);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Save Times'),
                        ),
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
  }

  Widget _buildTimeInputRow(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 44,
              child: TextFormField(
                controller: controller,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  hintText: 'e.g. 05:45 AM',
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  // Simple check for colon
                  if (!val.contains(':')) return 'Invalid format';
                  return null;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openPasteTextDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.cardDark : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Paste Timetable Text',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Paste text lines matching days of the month with chronological times (Fajr, Sunrise, Zuhr, Asr, Maghrib, Isha).',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                maxLines: 8,
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  hintText:
                      'e.g.\n1 Fri 04:30 05:45 12:15 15:45 18:45 20:00\n2 Sat 04:31 05:46 12:15 15:46 18:46 20:01',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                final pasted = textController.text;
                if (pasted.trim().isNotEmpty) {
                  controller.parseAndSetOcrText(pasted);
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Parse'),
            ),
          ],
        );
      },
    );
  }

  void _showClearConfirmationDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.cardDark : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Clear overrides?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'This will clear all manual prayer times for this month and revert them to default calculations.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                controller.clearMonthTimetable();
                Navigator.pop(context);
              },
              child: const Text(
                'Clear Override',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
