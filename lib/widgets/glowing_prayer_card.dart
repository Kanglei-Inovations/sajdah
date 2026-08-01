import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'glass_card.dart';
import '../core/theme/app_theme.dart';

class GlowingPrayerCard extends StatefulWidget {
  final String title;
  final DateTime time;
  final String status; // 'completed', 'current', 'upcoming', 'missed'
  final VoidCallback onTap;

  const GlowingPrayerCard({
    super.key,
    required this.title,
    required this.time,
    required this.status,
    required this.onTap,
  });

  @override
  State<GlowingPrayerCard> createState() => _GlowingPrayerCardState();
}

class _GlowingPrayerCardState extends State<GlowingPrayerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(
        seconds: 1500 ~/ 1000 == 0 ? 2 : 1,
      ), // 1.5 seconds pulse
    );
    _glowAnimation = Tween<double>(begin: 4.0, end: 12.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.status == 'current' || widget.status == 'upcoming') {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant GlowingPrayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == 'current' || widget.status == 'upcoming') {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formattedTime = DateFormat('hh:mm a').format(widget.time);

    // Styling based on status
    Color cardBgColor = Colors.transparent;
    Border? cardBorder;
    double opacity = 1.0;
    Widget statusIcon = const SizedBox();
    List<BoxShadow>? glowShadows;

    switch (widget.status) {
      case 'completed':
        opacity = 0.55;
        cardBgColor = isDark
            ? Colors.white.withValues(alpha: 0.02)
            : Colors.black.withValues(alpha: 0.02);
        cardBorder = Border.all(
          color: Colors.grey.withValues(alpha: 0.3),
          width: 1,
        );
        statusIcon = const Icon(
          Icons.check_circle,
          color: AppColors.primary,
          size: 18,
        );
        break;

      case 'current':
        opacity = 1.0;
        cardBgColor = AppColors.primary.withValues(alpha: 0.12);
        cardBorder = Border.all(color: AppColors.primary, width: 2);
        statusIcon = const Text('🟢', style: TextStyle(fontSize: 10));

        // Glowing animation for current prayer
        glowShadows = [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: _glowAnimation.value,
            spreadRadius: _glowAnimation.value / 4,
          ),
        ];
        break;

      case 'upcoming':
        opacity = 1.0;
        cardBorder = Border.all(
          color: AppColors.secondary.withValues(alpha: 0.6),
          width: 1.2,
        );
        statusIcon = const Text('⏳', style: TextStyle(fontSize: 11));
        break;

      case 'missed':
        opacity = 0.6;
        cardBgColor = Colors.red.withValues(alpha: 0.05);
        cardBorder = Border.all(
          color: Colors.red.withValues(alpha: 0.4),
          width: 1,
        );
        statusIcon = const Icon(Icons.cancel, color: Colors.red, size: 18);
        break;
    }

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 120,
            margin: const EdgeInsets.only(right: 12, top: 4, bottom: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: glowShadows,
            ),
            child: Opacity(
              opacity: opacity,
              child: GlassCard(
                borderRadius: 20,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                border: cardBorder,
                gradient: cardBgColor != Colors.transparent
                    ? LinearGradient(colors: [cardBgColor, cardBgColor])
                    : null,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 96,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: widget.status == 'current'
                                    ? AppColors.primary
                                    : (isDark
                                          ? Colors.white
                                          : AppColors.textLightPrimary),
                              ),
                            ),
                            statusIcon,
                          ],
                        ),
                        const SizedBox(height: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formattedTime.split(' ')[0],
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textLightPrimary,
                              ),
                            ),
                            Text(
                              formattedTime.split(' ')[1],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.textDarkSecondary
                                    : AppColors.textLightSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
