import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sajdah/core/services/storage_service.dart';
import 'package:sajdah/core/services/clock_service.dart';
import 'package:sajdah/core/services/notification_service.dart';
import 'package:sajdah/data/repository/prayer_repository.dart';
import 'package:sajdah/main.dart';

void main() {
  testWidgets('App compile and load smoke test', (WidgetTester tester) async {
    // Initialize dependencies in test environment
    await Get.putAsync(() => StorageService().init());
    await Get.putAsync(() => ClockService().init());
    await Get.putAsync(() => NotificationService().init());
    Get.put(PrayerRepository());

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp(
      initialThemeMode: ThemeMode.dark,
      initialLanguageCode: 'en',
    ));

    // Verify that the app widget is pumped without errors.
    expect(find.byType(MyApp), findsOneWidget);

    // Pump frames to render initial frame
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Clean up dependencies and cancel timers
    try {
      Get.find<ClockService>().onClose();
    } catch (_) {}
    Get.reset();
  });
}



