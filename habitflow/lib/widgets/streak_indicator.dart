import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

enum _StreakTier { bronze, silver, gold, diamond }

class StreakIndicator extends StatefulWidget {
  final int streak;
  final bool compact;

  const StreakIndicator({
    super.key,
    required this.streak,
    this.compact = false,
  });

  @override
  State<StreakIndicator> createState() => _StreakIndicatorState();
}

class _StreakIndicatorState extends State<StreakIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  _StreakTier get _tier {
    if (widget.streak >= 30) return _StreakTier.diamond;
    if (widget.streak >= 14) return _StreakTier.gold;
    if (widget.streak >= 7) return _StreakTier.silver;
    return _StreakTier.bronze;
  }

  Color get _tierColor {
    switch (_tier) {
      case _StreakTier.bronze:
        return AppColors.streakBronze;
      case _StreakTier.silver:
        return AppColors.streakSilver;
      case _StreakTier.gold:
        return AppColors.streakGold;
      case _StreakTier.diamond:
        return AppColors.streakDiamond;
    }
  }

  Color get _tierColorDark {
    switch (_tier) {
      case _StreakTier.bronze:
        return const Color(0xFFA0622A);
      case _StreakTier.silver:
        return const Color(0xFF8A8A8A);
      case _StreakTier.gold:
        return AppColors.streakFireHot;
      case _StreakTier.diamond:
        return const Color(0xFF7EC8E3);
    }
  }

  String get _tierLabel {
    switch (_tier) {
      case _StreakTier.bronze:
        return 'Bronze Streak';
      case _StreakTier.silver:
        return 'Silver Streak';
      case _StreakTier.gold:
        return 'Gold Streak';
      case _StreakTier.diamond:
        return 'Diamond Streak';
    }
  }

  bool get _shouldAnimate =>
      _tier == _StreakTier.silver ||
      _tier == _StreakTier.gold ||
      _tier == _StreakTier.diamond;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: Duration(milliseconds: _tier == _StreakTier.diamond ? 1200 : 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    if (_shouldAnimate) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(StreakIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.streak != widget.streak) {
      if (_shouldAnimate && !_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      } else if (!_shouldAnimate && _pulseController.isAnimating) {
        _pulseController.stop();
        _pulseController.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.streak <= 0) return const SizedBox.shrink();
    final theme = Theme.of(context);

    if (widget.compact) {
      return _buildCompact(theme);
    }
    return _buildFull(theme);
  }

  Widget _buildCompact(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _tierColor.withValues(alpha: 0.18),
            _tierColorDark.withValues(alpha: 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildFireIcon(size: 16),
          const SizedBox(width: 4),
          Text(
            '${widget.streak}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: _tierColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFull(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_tierColor, _tierColorDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _tierColor.withValues(alpha: 0.35),
            blurRadius: _tier == _StreakTier.gold || _tier == _StreakTier.diamond ? 14 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildFireIcon(size: 26),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.streak}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                _tierLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          if (_tier == _StreakTier.diamond) ...[
            const SizedBox(width: 6),
            _buildSparkle(),
          ],
        ],
      ),
    );
  }

  Widget _buildFireIcon({required double size}) {
    Widget icon = Icon(
      Icons.local_fire_department_rounded,
      size: size,
      color: widget.compact ? _tierColor : Colors.white,
    );

    // Add glow for gold and diamond
    if (_tier == _StreakTier.gold || _tier == _StreakTier.diamond) {
      icon = Stack(
        alignment: Alignment.center,
        children: [
          // Glow behind
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, _) => Container(
              width: size * 1.4 * _pulseAnimation.value,
              height: size * 1.4 * _pulseAnimation.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _tierColor.withValues(
                      alpha: widget.compact ? 0.3 : 0.5,
                    ),
                    blurRadius: size * 0.6,
                  ),
                ],
              ),
            ),
          ),
          icon,
        ],
      );
    }

    if (!_shouldAnimate) return icon;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) => Transform.scale(
        scale: _pulseAnimation.value,
        child: child,
      ),
      child: icon,
    );
  }

  Widget _buildSparkle() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, _) => CustomPaint(
        size: const Size(18, 18),
        painter: _SparklePainter(
          progress: _pulseAnimation.value,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Simple AnimatedWidget wrapper
class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext, Widget?) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) => builder(context, child);
}

/// Paints a 4-point sparkle star
class _SparklePainter extends CustomPainter {
  final double progress;
  final Color color;

  _SparklePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = 0.5 + (progress - 0.92) / (1.08 - 0.92) * 0.5;
    final paint = Paint()
      ..color = color.withValues(alpha: (scale).clamp(0.3, 0.9))
      ..style = PaintingStyle.fill;

    final armLength = size.width * 0.45 * scale.clamp(0.5, 1.0);
    final armWidth = size.width * 0.08;

    final path = Path();
    // 4-point star
    for (int i = 0; i < 4; i++) {
      final angle = (pi / 2) * i - pi / 2;
      final tip = Offset(
        center.dx + cos(angle) * armLength,
        center.dy + sin(angle) * armLength,
      );
      final leftAngle = angle - pi / 2;
      final rightAngle = angle + pi / 2;
      final left = Offset(
        center.dx + cos(leftAngle) * armWidth,
        center.dy + sin(leftAngle) * armWidth,
      );
      final right = Offset(
        center.dx + cos(rightAngle) * armWidth,
        center.dy + sin(rightAngle) * armWidth,
      );
      if (i == 0) {
        path.moveTo(tip.dx, tip.dy);
      } else {
        path.lineTo(tip.dx, tip.dy);
      }
      path.lineTo(right.dx, right.dy);
      // next tip would continue
    }
    path.close();

    canvas.drawPath(path, paint);

    // Small center dot
    canvas.drawCircle(
      center,
      armWidth * 0.8,
      Paint()..color = color.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) =>
      old.progress != progress;
}
