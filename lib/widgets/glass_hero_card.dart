import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'glass_card.dart';
import '../core/theme/app_theme.dart';

class GlassHeroCard extends StatefulWidget {
  final String title;
  final String timeString;
  final String countdown;
  final double progress;
  final String? currentTitle;
  final String? currentTime;
  final String? currentRemaining;

  const GlassHeroCard({
    super.key,
    required this.title,
    required this.timeString,
    required this.countdown,
    required this.progress,
    this.currentTitle,
    this.currentTime,
    this.currentRemaining,
  });

  @override
  State<GlassHeroCard> createState() => _GlassHeroCardState();
}

class _GlassHeroCardState extends State<GlassHeroCard>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late AnimationController _pulseController;
  final List<_Particle> _particles = List.generate(15, (_) => _Particle());

  @override
  void initState() {
    super.initState();

    // Continuous floating particles loop with AnimatedBuilder
    _particleController =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..addListener(() {
            for (var p in _particles) {
              p.update();
            }
          })
          ..repeat();

    // Pulse animation for the countdown
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _particleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      borderRadius: 24,
      padding: EdgeInsets.zero,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [
                AppColors.primary.withValues(alpha: 0.25),
                AppColors.cardDark.withValues(alpha: 0.4),
                const Color(0xFF0D8B5A).withValues(alpha: 0.05),
              ]
            : [
                AppColors.primary.withValues(alpha: 0.15),
                Colors.white.withValues(alpha: 0.7),
                AppColors.secondary.withValues(alpha: 0.05),
              ],
      ),
      child: Stack(
        children: [
          // 1. Painted Mosque Silhouette at the bottom
          Positioned.fill(
            child: CustomPaint(
              painter: MosqueSilhouettePainter(
                color: isDark
                    ? AppColors.primary.withValues(alpha: 0.15)
                    : AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
          ),

          // 2. Animated floating gold particles
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _ParticlePainter(particles: _particles),
                );
              },
            ),
          ),

          // 3. Card Content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text('🕌', style: TextStyle(fontSize: 15)),
                        const SizedBox(width: 6),
                        Text(
                          'UPCOMING PRAYER',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            color: isDark
                                ? AppColors.secondary
                                : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.timeString,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.white70
                              : AppColors.textLightPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Event Title & Countdown Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                        color: isDark
                            ? Colors.white
                            : AppColors.textLightPrimary,
                      ),
                    ),
                    // Ripple glow countdown text
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final scale = 1.0 + (_pulseController.value * 0.03);
                        return Transform.scale(
                          scale: scale,
                          alignment: Alignment.centerRight,
                          child: Text(
                            widget.countdown,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondary,
                              shadows: [
                                Shadow(
                                  color: AppColors.secondary.withValues(
                                    alpha: 0.4 * _pulseController.value,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 0),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: widget.progress,
                    color: AppColors.secondary,
                    backgroundColor: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : AppColors.primary.withValues(alpha: 0.1),
                    minHeight: 3,
                  ),
                ),

                // Integrated Current Prayer Strip
                if (widget.currentTitle != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.25)
                          : Colors.white.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ACTIVE NOW',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    color: isDark
                                        ? AppColors.textDarkSecondary
                                        : AppColors.textLightSecondary,
                                  ),
                                ),
                                Text(
                                  '${widget.currentTitle} • ${widget.currentTime}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.white
                                        : AppColors.textLightPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'REMAINING',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textLightSecondary,
                              ),
                            ),
                            Text(
                              widget.currentRemaining ?? '00:00:00',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper model for particle positioning
class _Particle {
  late double x;
  late double y;
  late double speed;
  late double size;
  late double opacity;

  _Particle() {
    reset();
    y = math.Random().nextDouble(); // Random start height on init
  }

  void reset() {
    final rand = math.Random();
    x = rand.nextDouble();
    y = 1.0;
    speed = 0.001 + rand.nextDouble() * 0.0015;
    size = 1.0 + rand.nextDouble() * 3.0;
    opacity = 0.15 + rand.nextDouble() * 0.45;
  }

  void update() {
    y -= speed;
    if (y < 0) {
      reset();
    }
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;

  _ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      paint.color = AppColors.secondary.withValues(alpha: p.opacity);
      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MosqueSilhouettePainter extends CustomPainter {
  final Color color;

  MosqueSilhouettePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final h = size.height;
    final w = size.width;

    // Start at bottom left
    path.moveTo(0, h);
    path.lineTo(0, h * 0.7);

    // Left Minaret
    path.lineTo(w * 0.1, h * 0.7);
    path.lineTo(w * 0.1, h * 0.5);
    // Minaret dome
    path.quadraticBezierTo(w * 0.125, h * 0.45, w * 0.15, h * 0.5);
    path.lineTo(w * 0.15, h * 0.7);
    path.lineTo(w * 0.22, h * 0.75);

    // Small Dome Left
    path.lineTo(w * 0.25, h * 0.75);
    path.quadraticBezierTo(w * 0.3, h * 0.65, w * 0.35, h * 0.75);
    path.lineTo(w * 0.38, h * 0.75);

    // Central Dome (Main Dome)
    path.quadraticBezierTo(w * 0.5, h * 0.45, w * 0.62, h * 0.75);
    path.lineTo(w * 0.65, h * 0.75);

    // Small Dome Right
    path.quadraticBezierTo(w * 0.7, h * 0.65, w * 0.75, h * 0.75);
    path.lineTo(w * 0.78, h * 0.75);

    // Right Minaret
    path.lineTo(w * 0.85, h * 0.7);
    path.lineTo(w * 0.85, h * 0.5);
    // Minaret dome
    path.quadraticBezierTo(w * 0.875, h * 0.45, w * 0.9, h * 0.5);
    path.lineTo(w * 0.9, h * 0.7);
    path.lineTo(w, h * 0.7);

    path.lineTo(w, h);
    path.close();

    canvas.drawPath(path, paint);

    // Draw tiny crescents on spires (aesthetic details)
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Center spire line
    canvas.drawLine(
      Offset(w * 0.5, h * 0.57),
      Offset(w * 0.5, h * 0.52),
      strokePaint,
    );
    // Draw crescent curve
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.503, h * 0.51), width: 8, height: 8),
      -math.pi / 2,
      math.pi,
      false,
      strokePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
