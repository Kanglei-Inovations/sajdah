import 'dart:math' as math;
import 'package:flutter/material.dart';

class ArGridPainter extends CustomPainter {
  final double offsetAngle; // difference between Qibla angle and device heading
  final bool isAligned;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isDark;

  ArGridPainter({
    required this.offsetAngle,
    required this.isAligned,
    required this.primaryColor,
    required this.secondaryColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.45;
    final centerX = size.width / 2;

    // 1. Draw Horizon Line
    final horizonPaint = Paint()
      ..color = (isAligned ? primaryColor : secondaryColor).withValues(alpha: 0.3)
      ..strokeWidth = 1.5;

    canvas.drawLine(
      Offset(0, horizonY),
      Offset(size.width, horizonY),
      horizonPaint,
    );

    // 2. Draw 3D Perspective Grid Lines (Ground Plane)
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06)
      ..strokeWidth = 1.0;

    const int lineCount = 12;
    for (int i = 0; i <= lineCount; i++) {
      double startX = (size.width / lineCount) * i;
      // Perspective convergence to horizon center
      double endX = centerX + (startX - centerX) * 0.15;
      canvas.drawLine(
        Offset(startX, size.height),
        Offset(endX, horizonY),
        gridPaint,
      );
    }

    // Horizontal Perspective Grid Lines
    const int hLineCount = 6;
    for (int i = 1; i <= hLineCount; i++) {
      double progress = i / hLineCount;
      // Exponential spacing for perspective depth
      double y = horizonY + (size.height - horizonY) * math.pow(progress, 1.8);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // 3. Draw Directional Alignment Beam towards Qibla
    // Normalized offset angle (-180 to 180) mapped to X position on horizon
    // Field of view: approx 90 degrees wide
    double fovDegrees = 140.0;
    double targetX = centerX + (offsetAngle / (fovDegrees / 2)) * (size.width / 2);
    targetX = targetX.clamp(-size.width * 0.5, size.width * 1.5);

    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: isAligned
            ? [
                primaryColor.withValues(alpha: 0.6),
                primaryColor.withValues(alpha: 0.1),
                Colors.transparent,
              ]
            : [
                secondaryColor.withValues(alpha: 0.3),
                secondaryColor.withValues(alpha: 0.05),
                Colors.transparent,
              ],
      ).createShader(Rect.fromLTRB(0, horizonY - 40, size.width, size.height));

    Path beamPath = Path();
    beamPath.moveTo(centerX - 40, size.height);
    beamPath.lineTo(centerX + 40, size.height);
    beamPath.lineTo(targetX + 15, horizonY);
    beamPath.lineTo(targetX - 15, horizonY);
    beamPath.close();

    canvas.drawPath(beamPath, beamPaint);

    // 4. Center AR Reticle / Sight Ring
    final reticlePaint = Paint()
      ..color = isAligned
          ? primaryColor
          : (isDark ? Colors.white54 : Colors.black38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isAligned ? 2.5 : 1.2;

    canvas.drawCircle(Offset(centerX, horizonY), 32, reticlePaint);

    // Inner reticle dot
    final dotPaint = Paint()
      ..color = isAligned ? primaryColor : secondaryColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX, horizonY), isAligned ? 5 : 3, dotPaint);

    // Reticle crosshair ticks
    final tickPaint = Paint()
      ..color = isAligned ? primaryColor : (isDark ? Colors.white38 : Colors.black26)
      ..strokeWidth = 1.5;

    canvas.drawLine(
      Offset(centerX - 44, horizonY),
      Offset(centerX - 34, horizonY),
      tickPaint,
    );
    canvas.drawLine(
      Offset(centerX + 34, horizonY),
      Offset(centerX + 44, horizonY),
      tickPaint,
    );
    canvas.drawLine(
      Offset(centerX, horizonY - 44),
      Offset(centerX, horizonY - 34),
      tickPaint,
    );
    canvas.drawLine(
      Offset(centerX, horizonY + 34),
      Offset(centerX, horizonY + 44),
      tickPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ArGridPainter oldDelegate) {
    return oldDelegate.offsetAngle != offsetAngle ||
        oldDelegate.isAligned != isAligned ||
        oldDelegate.isDark != isDark;
  }
}
