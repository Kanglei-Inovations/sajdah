import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/glass_card.dart';

class QiblaView extends StatefulWidget {
  const QiblaView({super.key});

  @override
  State<QiblaView> createState() => _QiblaViewState();
}

class _QiblaViewState extends State<QiblaView> {
  final _deviceSupport = FlutterQiblah.androidDeviceSensorSupport();

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      await Geolocator.openAppSettings();
    }

    setState(() {});
  }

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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Qibla Direction',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: isDark ? Colors.white : AppColors.textLightPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Accurate Kaaba direction using device compass and location',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textLightSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                // Compass Container
                Expanded(
                  child: FutureBuilder(
                    future: _deviceSupport,
                    builder: (context, AsyncSnapshot<bool?> snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return _buildErrorWidget(
                          'Error detecting compass sensor: ${snapshot.error}',
                        );
                      }

                      if (snapshot.data == true) {
                        return StreamBuilder(
                          stream: FlutterQiblah.qiblahStream,
                          builder:
                              (
                                context,
                                AsyncSnapshot<QiblahDirection> qiblahSnapshot,
                              ) {
                                if (qiblahSnapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primary,
                                    ),
                                  );
                                }

                                if (qiblahSnapshot.hasData &&
                                    qiblahSnapshot.data != null) {
                                  return _buildCompassView(
                                    context,
                                    qiblahSnapshot.data!,
                                    isDark,
                                  );
                                }

                                // Fallback to compass direction stream with fixed Manipur Qibla angle (277.5°)
                                return StreamBuilder(
                                  stream: FlutterQiblah.qiblahStream,
                                  builder: (context, snapshot) {
                                    return _buildPermissionRequestWidget(
                                      context,
                                      isDark,
                                    );
                                  },
                                );
                              },
                        );
                      } else {
                        // Sensor not available fallback
                        return _buildNoSensorFallback(context, isDark);
                      }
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

  Widget _buildCompassView(
    BuildContext context,
    QiblahDirection qiblahDirection,
    bool isDark,
  ) {
    // qiblahDirection.qiblah is the angle of Qibla relative to North
    // qiblahDirection.direction is device heading angle
    final double compassHeading = qiblahDirection.direction;
    final double qiblahAngle = qiblahDirection.qiblah;
    final double offset =
        qiblahDirection.offset; // Direction angle minus compass heading

    final bool isAligned = (offset.abs() < 5.0 || (360 - offset.abs()) < 5.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Angle text pill
        GlassCard(
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🕋', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Text(
                '${qiblahAngle.toStringAsFixed(1)}° N',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.secondary : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // Compass Rose Container
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer Glowing Alignment Circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isAligned
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : AppColors.primary.withValues(alpha: 0.04)),
                  border: Border.all(
                    color: isAligned
                        ? AppColors.primary
                        : AppColors.secondary.withValues(alpha: 0.4),
                    width: isAligned ? 3 : 1.5,
                  ),
                  boxShadow: isAligned
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 25,
                            spreadRadius: 5,
                          ),
                        ]
                      : [],
                ),
              ),

              // Rotating Compass Dial (Rotates opposite to device heading)
              Transform.rotate(
                angle: (compassHeading * (math.pi / 180) * -1),
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Cardinal Directions (N, E, S, W)
                      Positioned(
                        top: 12,
                        child: Text(
                          'N',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.redAccent : Colors.red,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 16,
                        child: Text(
                          'E',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 12,
                        child: Text(
                          'S',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        child: Text(
                          'W',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Qibla Needle Pointing to Kaaba angle
              // qiblahDirection.qiblah is Qibla bearing from True North (e.g. 277.5°)
              // compassHeading is current device heading from True North (e.g. 0° to 360°)
              // The needle's angle relative to top of phone = (qiblah - compassHeading)
              AnimatedRotation(
                turns: ((qiblahAngle - compassHeading) / 360.0),
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                child: SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 15,
                        child: Column(
                          children: [
                            const Text('🕋', style: TextStyle(fontSize: 28)),
                            const SizedBox(height: 2),
                            Icon(
                              Icons.navigation,
                              size: 34,
                              color: isAligned
                                  ? AppColors.primary
                                  : AppColors.secondary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // Alignment Indicator Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isAligned
                ? AppColors.primary.withValues(alpha: 0.2)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.05)),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isAligned ? AppColors.primary : Colors.transparent,
            ),
          ),
          child: Text(
            isAligned
                ? '✨ Perfectly Facing Qibla'
                : 'Rotate phone to align with Kaaba 🕋',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isAligned
                  ? AppColors.primary
                  : (isDark ? Colors.white70 : AppColors.textLightPrimary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoSensorFallback(BuildContext context, bool isDark) {
    return Center(
      child: GlassCard(
        borderRadius: 24,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🧭', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text(
              'Compass Sensor Unavailable',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textLightPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your device lacks a hardware magnetometer compass sensor. Qibla angle from Manipur/Imphal is approximately 277.5° West-North-West.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textLightSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionRequestWidget(BuildContext context, bool isDark) {
    return Center(
      child: GlassCard(
        borderRadius: 24,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📍', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 14),
            Text(
              'Location Access Required',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textLightPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Qibla direction requires your device location to accurately compute Kaaba angle. Please grant location access.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textLightSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                LocationPermission permission =
                    await Geolocator.checkPermission();
                if (permission == LocationPermission.denied) {
                  permission = await Geolocator.requestPermission();
                }
                if (permission == LocationPermission.deniedForever ||
                    permission == LocationPermission.denied) {
                  await Geolocator.openAppSettings();
                }
                setState(() {});
              },
              icon: const Icon(Icons.settings, size: 18, color: Colors.white),
              label: const Text(
                'Grant Location / Open Settings',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.redAccent, fontSize: 13),
        ),
      ),
    );
  }
}
