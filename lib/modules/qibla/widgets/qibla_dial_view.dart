import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/glass_card.dart';

class QiblaDialView extends StatelessWidget {
  final double qiblahAngle;
  final double compassHeading;
  final double offsetAngle;
  final double distanceKm;
  final bool isAligned;
  final bool isDark;
  final ValueChanged<double>? onAngleDrag;

  const QiblaDialView({
    super.key,
    required this.qiblahAngle,
    required this.compassHeading,
    required this.offsetAngle,
    required this.distanceKm,
    required this.isAligned,
    required this.isDark,
    this.onAngleDrag,
  });

  @override
  Widget build(BuildContext context) {
    // Relative angle for Kaaba on needle / central man rotation
    final double relativeAngle = (qiblahAngle - compassHeading);
    final double normalizedDelta = _normalizeAngle(offsetAngle);

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        if (onAngleDrag != null) {
          onAngleDrag!(-details.primaryDelta! * 0.4);
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Angle & Distance Header Pill
          GlassCard(
            borderRadius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🕋', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  '${qiblahAngle.toStringAsFixed(1)}° N',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.secondary : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 1,
                  height: 16,
                  color: Colors.grey.withValues(alpha: 0.3),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.near_me,
                  size: 16,
                  color: isDark ? Colors.white70 : AppColors.textLightSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  '${distanceKm.toStringAsFixed(0)} km',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark ? Colors.white70 : AppColors.textLightSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Interactive 3D Compass & Standing Man Container
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer Alignment Halo Ring
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 290,
                  height: 290,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isAligned
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.03)
                            : AppColors.primary.withValues(alpha: 0.03)),
                    border: Border.all(
                      color: isAligned
                          ? AppColors.primary
                          : AppColors.secondary.withValues(alpha: 0.3),
                      width: isAligned ? 3.5 : 1.5,
                    ),
                    boxShadow: isAligned
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              blurRadius: 30,
                              spreadRadius: 6,
                            ),
                          ]
                        : [],
                  ),
                ),

                // Rotating Compass Rose Dial (rotates opposite to device heading)
                Transform.rotate(
                  angle: (compassHeading * (math.pi / 180) * -1),
                  child: SizedBox(
                    width: 270,
                    height: 270,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Compass Tick Marks & Degree Numbers
                        CustomPaint(
                          size: const Size(270, 270),
                          painter: CompassTicksPainter(isDark: isDark),
                        ),

                        // Cardinal Directions (N, E, S, W)
                        Positioned(
                          top: 8,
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
                          right: 12,
                          child: Text(
                            'E',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          child: Text(
                            'S',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          child: Text(
                            'W',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Rotating Qibla Kaaba Badge on Needle Path
                AnimatedRotation(
                  turns: (relativeAngle / 360.0),
                  duration: const Duration(milliseconds: 100),
                  curve: Curves.easeOutCubic,
                  child: SizedBox(
                    width: 260,
                    height: 260,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Kaaba 3D Image Asset on top rim of dial
                        Positioned(
                          top: 2,
                          child: Column(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isAligned
                                        ? AppColors.primary
                                        : AppColors.secondary,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isAligned
                                              ? AppColors.primary
                                              : AppColors.secondary)
                                          .withValues(alpha: 0.5),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/kaaba_3d.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_drop_down,
                                color: isAligned
                                    ? AppColors.primary
                                    : AppColors.secondary,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Man Standing Facing Qibla Image in Center of Compass
                // Rotates in real time so body faces towards Kaaba badge!
                AnimatedRotation(
                  turns: (relativeAngle / 360.0),
                  duration: const Duration(milliseconds: 100),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    width: 125,
                    height: 125,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isAligned
                            ? AppColors.primary
                            : AppColors.secondary.withValues(alpha: 0.6),
                        width: isAligned ? 3 : 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isAligned ? AppColors.primary : Colors.black)
                              .withValues(alpha: 0.3),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/man_standing_qibla.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Live Direction Guidance Badge
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: isAligned
                  ? AppColors.primary.withValues(alpha: 0.2)
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.05)),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isAligned ? AppColors.primary : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isAligned ? '✨' : '🕋',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 8),
                Text(
                  isAligned
                      ? 'Perfectly Facing Kaaba (Qibla)'
                      : (normalizedDelta < 0
                          ? 'Rotate ${normalizedDelta.abs().toStringAsFixed(0)}° Left ◄'
                          : 'Rotate ${normalizedDelta.abs().toStringAsFixed(0)}° Right ►'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isAligned
                        ? AppColors.primary
                        : (isDark
                            ? Colors.white70
                            : AppColors.textLightPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _normalizeAngle(double angle) {
    double normalized = angle % 360;
    if (normalized > 180) normalized -= 360;
    if (normalized < -180) normalized += 360;
    return normalized;
  }
}

class CompassTicksPainter extends CustomPainter {
  final bool isDark;

  CompassTicksPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final tickPaint = Paint()
      ..color = (isDark ? Colors.white38 : Colors.black26)
      ..strokeWidth = 1.2;

    final majorTickPaint = Paint()
      ..color = (isDark ? Colors.white70 : Colors.black54)
      ..strokeWidth = 2.0;

    for (int i = 0; i < 360; i += 10) {
      final radians = i * (math.pi / 180);
      final isMajor = i % 30 == 0;
      final tickLength = isMajor ? 12.0 : 6.0;

      final inner = Offset(
        center.dx + (radius - tickLength) * math.sin(radians),
        center.dy - (radius - tickLength) * math.cos(radians),
      );
      final outer = Offset(
        center.dx + radius * math.sin(radians),
        center.dy - radius * math.cos(radians),
      );

      canvas.drawLine(inner, outer, isMajor ? majorTickPaint : tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CompassTicksPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
