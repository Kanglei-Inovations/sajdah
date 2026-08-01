import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/glass_card.dart';
import 'ar_grid_painter.dart';

class ArQiblaView extends StatelessWidget {
  final double qiblahAngle;
  final double compassHeading;
  final double offsetAngle;
  final double distanceKm;
  final bool isAligned;
  final bool isDark;
  final ValueChanged<double>? onAngleDrag;

  const ArQiblaView({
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        final centerX = screenWidth / 2;
        final horizonY = screenHeight * 0.45;

        // FOV calculations: 140 degrees horizontal view angle
        const double fovDegrees = 140.0;
        final double normalizedDelta = _normalizeAngle(offsetAngle);
        final bool isKaabaInFov = normalizedDelta.abs() <= (fovDegrees / 2);

        // Map delta angle to horizontal offset on screen
        final double relativeX =
            (normalizedDelta / (fovDegrees / 2)) * (screenWidth / 2);
        final double kaabaPositionX = centerX + relativeX;

        return GestureDetector(
          onHorizontalDragUpdate: (details) {
            if (onAngleDrag != null) {
              onAngleDrag!(-details.primaryDelta! * 0.4);
            }
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 1. Perspective AR Grid Canvas
              Positioned.fill(
                child: CustomPaint(
                  painter: ArGridPainter(
                    offsetAngle: normalizedDelta,
                    isAligned: isAligned,
                    primaryColor: AppColors.primary,
                    secondaryColor: AppColors.secondary,
                    isDark: isDark,
                  ),
                ),
              ),

              // 2. Horizon Floating Kaaba Image Asset
              if (isKaabaInFov)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 60),
                  curve: Curves.easeOutCubic,
                  left: (kaabaPositionX - 60).clamp(10.0, screenWidth - 130.0),
                  top: horizonY - 100,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Makkah Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isAligned
                              ? AppColors.primary
                              : AppColors.secondary.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: (isAligned
                                      ? AppColors.primary
                                      : AppColors.secondary)
                                  .withValues(alpha: 0.4),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🕋 ', style: TextStyle(fontSize: 12)),
                            Text(
                              'Kaaba • ${distanceKm.toStringAsFixed(0)} km',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Floating 3D Kaaba Image with Golden Halo
                      AnimatedScale(
                        scale: isAligned ? 1.2 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          width: 85,
                          height: 85,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isAligned
                                  ? AppColors.primary
                                  : AppColors.secondary,
                              width: isAligned ? 3 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (isAligned
                                        ? AppColors.primary
                                        : AppColors.secondary)
                                    .withValues(alpha: isAligned ? 0.6 : 0.3),
                                blurRadius: isAligned ? 25 : 15,
                                spreadRadius: isAligned ? 6 : 2,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/kaaba_3d.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.black87,
                                  child: const Center(
                                    child: Text(
                                      '🕋',
                                      style: TextStyle(fontSize: 42),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      // Vertical Ray line down to horizon
                      Container(
                        width: 2,
                        height: 18,
                        color:
                            (isAligned
                                    ? AppColors.primary
                                    : AppColors.secondary)
                                .withValues(alpha: 0.8),
                      ),
                    ],
                  ),
                ),

              // 3. Off-Screen Navigation Arrows (If Kaaba is outside screen FOV)
              if (!isKaabaInFov) ...[
                if (normalizedDelta < 0)
                  // Kaaba is to the Left
                  Positioned(
                    left: 16,
                    top: horizonY - 30,
                    child: GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppColors.secondary,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Turn Left ${normalizedDelta.abs().toStringAsFixed(0)}°',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textLightPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text('🕋', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  )
                else
                  // Kaaba is to the Right
                  Positioned(
                    right: 16,
                    top: horizonY - 30,
                    child: GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const Text('🕋', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 4),
                          Text(
                            'Turn Right ${normalizedDelta.abs().toStringAsFixed(0)}°',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textLightPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: AppColors.secondary,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],

              // 4. Standing Man Facing Qibla Widget (Bottom AR Ground Pad)
              Positioned(
                bottom: 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Standing Man on Pedestal Platform
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Illuminated Base Pedestal Disc
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 160,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isAligned
                                  ? [
                                      AppColors.primary.withValues(alpha: 0.5),
                                      AppColors.primary.withValues(alpha: 0.1),
                                      Colors.transparent,
                                    ]
                                  : [
                                      AppColors.secondary.withValues(alpha: 0.3),
                                      AppColors.secondary.withValues(
                                        alpha: 0.05,
                                      ),
                                      Colors.transparent,
                                    ],
                            ),
                            border: Border.all(
                              color: isAligned
                                  ? AppColors.primary
                                  : AppColors.secondary.withValues(alpha: 0.5),
                              width: isAligned ? 2.5 : 1.5,
                            ),
                            boxShadow: isAligned
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.4,
                                      ),
                                      blurRadius: 20,
                                      spreadRadius: 4,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.explore_outlined,
                              size: 44,
                              color: (isAligned
                                      ? AppColors.primary
                                      : AppColors.secondary)
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                        ),

                        // Man Standing Facing Qibla Image (Rotates on Platform to face Qibla)
                        Transform.rotate(
                          angle: normalizedDelta * (math.pi / 180),
                          child: Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: (isAligned
                                          ? AppColors.primary
                                          : Colors.black)
                                      .withValues(alpha: 0.25),
                                  blurRadius: 15,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/man_standing_qibla.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Text(
                                      '🧍',
                                      style: TextStyle(fontSize: 60),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Stance & Alignment Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isAligned
                            ? AppColors.primary.withValues(alpha: 0.25)
                            : (isDark
                                ? Colors.black54
                                : Colors.white.withValues(alpha: 0.8)),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isAligned
                              ? AppColors.primary
                              : (isDark ? Colors.white24 : Colors.black12),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isAligned
                                ? Icons.check_circle
                                : Icons.touch_app_outlined,
                            size: 15,
                            color: isAligned
                                ? AppColors.primary
                                : AppColors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isAligned
                                ? 'Facing Qibla • Ready for Qiyam'
                                : 'Swipe or rotate phone to align',
                            style: TextStyle(
                              fontSize: 11,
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
              ),
            ],
          ),
        );
      },
    );
  }

  double _normalizeAngle(double angle) {
    double normalized = angle % 360;
    if (normalized > 180) normalized -= 360;
    if (normalized < -180) normalized += 360;
    return normalized;
  }
}
