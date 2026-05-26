import 'package:flutter/material.dart';

class AnimatedGradientBg extends StatefulWidget {
  final Widget child;
  final List<Color>? colors;

  const AnimatedGradientBg({
    super.key,
    required this.child,
    this.colors,
  });

  @override
  State<AnimatedGradientBg> createState() => _AnimatedGradientBgState();
}

class _AnimatedGradientBgState extends State<AnimatedGradientBg>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultColors = widget.colors ?? [
      const Color(0xFF6C63FF),
      const Color(0xFF8B83FF),
      const Color(0xFFFF6584),
    ];

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: defaultColors,
              begin: Alignment.topLeft +
                  Alignment(
                    _animation.value * 0.4 - 0.2,
                    _animation.value * 0.4 - 0.2,
                  ),
              end: Alignment.bottomRight -
                  Alignment(
                    _animation.value * 0.4 - 0.2,
                    _animation.value * 0.4 - 0.2,
                  ),
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}
