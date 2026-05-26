import 'dart:ui';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class StatsCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  State<StatsCard> createState() => _StatsCardState();
}

class _StatsCardState extends State<StatsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _countController;
  late Animation<double> _countAnimation;
  String _previousValue = '';

  // Try to parse value as a number for animation
  double? _parseNumeric(String val) {
    // Strip non-numeric suffix (e.g., "85%" -> 85, "12.5" -> 12.5)
    final cleaned = val.replaceAll(RegExp(r'[^0-9.]'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  String? _getValueSuffix(String val) {
    final match = RegExp(r'[^0-9.]+$').firstMatch(val);
    return match?.group(0);
  }

  @override
  void initState() {
    super.initState();
    _previousValue = widget.value;
    _countController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    final numVal = _parseNumeric(widget.value);
    if (numVal != null) {
      _countAnimation = Tween<double>(begin: 0, end: numVal).animate(
        CurvedAnimation(parent: _countController, curve: Curves.easeOutCubic),
      );
      _countController.forward();
    } else {
      _countAnimation = const AlwaysStoppedAnimation(1.0);
    }
  }

  @override
  void didUpdateWidget(StatsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final oldNum = _parseNumeric(_previousValue);
      final newNum = _parseNumeric(widget.value);
      if (oldNum != null && newNum != null) {
        _countAnimation = Tween<double>(begin: oldNum, end: newNum).animate(
          CurvedAnimation(parent: _countController, curve: Curves.easeOutCubic),
        );
        _countController.forward(from: 0);
      }
      _previousValue = widget.value;
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  String _formatAnimatedValue(double animValue) {
    final numVal = _parseNumeric(widget.value);
    if (numVal == null) return widget.value;
    final suffix = _getValueSuffix(widget.value) ?? '';
    // If the original value was an integer, show integer
    if (widget.value.contains('.')) {
      return '${animValue.toStringAsFixed(1)}$suffix';
    }
    return '${animValue.round()}$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.glassDark : AppColors.glassLight,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? AppColors.glassBorderDark
                  : AppColors.glassBorderLight,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Gradient accent bar
              Container(
                height: 3,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.color,
                      widget.color.withValues(alpha: 0.4),
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon container (slightly larger)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: widget.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(widget.icon, color: widget.color, size: 24),
                    ),
                    const SizedBox(height: 14),
                    // Animated value
                    AnimatedBuilder(
                      animation: _countController,
                      builder: (context, _) {
                        final numVal = _parseNumeric(widget.value);
                        final displayValue = numVal != null
                            ? _formatAnimatedValue(_countAnimation.value)
                            : widget.value;
                        return Text(
                          displayValue,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 2),
                    Text(widget.title, style: theme.textTheme.bodySmall),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        widget.subtitle!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: widget.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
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
