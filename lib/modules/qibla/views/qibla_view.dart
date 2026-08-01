import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/glass_card.dart';
import '../widgets/ar_qibla_view.dart';
import '../widgets/qibla_dial_view.dart';

class QiblaView extends StatefulWidget {
  const QiblaView({super.key});

  @override
  State<QiblaView> createState() => _QiblaViewState();
}

class _QiblaViewState extends State<QiblaView> {
  final _deviceSupport = FlutterQiblah.androidDeviceSensorSupport();
  StreamSubscription<QiblahDirection>? _qiblahSubscription;
  QiblahDirection? _latestQiblahDir;

  bool _isArViewMode = true; // True: AR 3D View, False: 3D Dial View
  double _distanceToKaaba = 4520; // Default approx distance in KM
  double _manualAngleOffset = 0.0; // Touch drag / Manual rotation offset

  @override
  void initState() {
    super.initState();
    _initSensorsAndPermissions();
  }

  @override
  void dispose() {
    _qiblahSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initSensorsAndPermissions() async {
    try {
      // 1. Request location permissions via FlutterQiblah & Geolocator
      await FlutterQiblah.requestPermissions();

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        await Geolocator.openAppSettings();
      } else {
        _calculateDistanceToKaaba();
      }

      // 2. Active continuous subscription to hardware compass stream
      _qiblahSubscription?.cancel();
      _qiblahSubscription = FlutterQiblah.qiblahStream.listen(
        (QiblahDirection qiblahDir) {
          if (mounted) {
            setState(() {
              _latestQiblahDir = qiblahDir;
            });
          }
        },
        onError: (error) {
          debugPrint('Qiblah sensor stream error: $error');
        },
      );
    } catch (e) {
      debugPrint('Error initializing Qibla sensors: $e');
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _calculateDistanceToKaaba() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );
      double dist = _haversineDistance(
        pos.latitude,
        pos.longitude,
        21.422487, // Kaaba Lat
        39.826206, // Kaaba Long
      );
      if (mounted) {
        setState(() {
          _distanceToKaaba = dist;
        });
      }
    } catch (_) {
      // Fallback distance remains 4520 km
    }
  }

  double _haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double r = 6371.0;
    double dLat = (lat2 - lat1) * math.pi / 180.0;
    double dLon = (lon2 - lon1) * math.pi / 180.0;
    double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  void _showCalibrationDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor:
                isDark ? AppColors.cardDark : AppColors.cardLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Row(
              children: [
                const Text('🧭 ', style: TextStyle(fontSize: 22)),
                Text(
                  'Compass Calibration',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textLightPrimary,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.sync,
                  size: 48,
                  color: AppColors.secondary,
                ),
                const SizedBox(height: 14),
                Text(
                  '1. Wave your phone in a Figure-8 motion in the air 3 to 4 times for real-time automatic orientation.\n2. You can also swipe left/right on screen anytime to adjust.',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textLightSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Keep device away from metallic phone cases or magnetic mounts.',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white70 : AppColors.textLightPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() => _manualAngleOffset = 0.0);
                  Navigator.pop(context);
                },
                child: const Text(
                  'Reset Angle',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Got it',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
    );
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
                ? [AppColors.bgDark, const Color(0xFF07110C)]
                : [AppColors.bgLight, const Color(0xFFE5EBE3)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AR Qibla Direction',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textLightPrimary,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Colors.greenAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Real-time compass direction auto-tracking',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textLightSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Reset / Calibration Controls
                    Row(
                      children: [
                        if (_manualAngleOffset != 0.0)
                          IconButton(
                            onPressed: () => setState(() => _manualAngleOffset = 0.0),
                            tooltip: 'Reset to Compass Sensor',
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withValues(alpha: 0.2),
                              ),
                              child: const Icon(
                                Icons.refresh,
                                size: 18,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        IconButton(
                          onPressed: () => _showCalibrationDialog(context, isDark),
                          tooltip: 'Calibration Guide',
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.05),
                            ),
                            child: const Icon(
                              Icons.tune,
                              size: 20,
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Mode Switcher Bar (AR 3D View vs 3D Dial View)
                GlassCard(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isArViewMode = true),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _isArViewMode
                                  ? AppColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.view_in_ar_rounded,
                                  size: 18,
                                  color: _isArViewMode
                                      ? Colors.white
                                      : (isDark
                                          ? Colors.white70
                                          : AppColors.textLightSecondary),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'AR 3D View',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: _isArViewMode
                                        ? Colors.white
                                        : (isDark
                                            ? Colors.white70
                                            : AppColors.textLightSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isArViewMode = false),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: !_isArViewMode
                                  ? AppColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.explore_outlined,
                                  size: 18,
                                  color: !_isArViewMode
                                      ? Colors.white
                                      : (isDark
                                          ? Colors.white70
                                          : AppColors.textLightSecondary),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '3D Dial View',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: !_isArViewMode
                                        ? Colors.white
                                        : (isDark
                                            ? Colors.white70
                                            : AppColors.textLightSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Main Interactive Qibla View Container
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

                      return StreamBuilder(
                        stream: FlutterQiblah.qiblahStream,
                        builder: (
                          context,
                          AsyncSnapshot<QiblahDirection> qiblahSnapshot,
                        ) {
                          final qiblahDir = qiblahSnapshot.data ?? _latestQiblahDir;

                          double rawHeading = qiblahDir?.direction ?? 0.0;
                          double qiblahAngle = qiblahDir?.qiblah ?? 277.5;

                          double effectiveHeading = (rawHeading + _manualAngleOffset) % 360;
                          if (effectiveHeading < 0) effectiveHeading += 360;

                          double offset = (qiblahAngle - effectiveHeading);

                          final bool isAligned = (offset.abs() < 4.0 ||
                              (360 - offset.abs()) < 4.0);

                          return _isArViewMode
                              ? ArQiblaView(
                                  qiblahAngle: qiblahAngle,
                                  compassHeading: effectiveHeading,
                                  offsetAngle: offset,
                                  distanceKm: _distanceToKaaba,
                                  isAligned: isAligned,
                                  isDark: isDark,
                                  onAngleDrag: (delta) {
                                    setState(() {
                                      _manualAngleOffset += delta;
                                    });
                                  },
                                )
                              : QiblaDialView(
                                  qiblahAngle: qiblahAngle,
                                  compassHeading: effectiveHeading,
                                  offsetAngle: offset,
                                  distanceKm: _distanceToKaaba,
                                  isAligned: isAligned,
                                  isDark: isDark,
                                  onAngleDrag: (delta) {
                                    setState(() {
                                      _manualAngleOffset += delta;
                                    });
                                  },
                                );
                        },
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
}
