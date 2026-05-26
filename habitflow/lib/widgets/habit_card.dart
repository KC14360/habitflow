import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../utils/constants.dart';
import 'streak_indicator.dart';
import 'category_chip.dart';

class HabitCard extends StatefulWidget {
  final HabitModel habit;
  final bool isCompleted;
  final int currentStreak;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onJournal;

  const HabitCard({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.currentStreak,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
    this.onJournal,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> with SingleTickerProviderStateMixin {
  late AnimationController _completionController;
  late Animation<double> _scaleAnimation;
  final List<Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _completionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..addListener(() {
        if (mounted) setState(() {});
      });

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.95), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.05), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(
      parent: _completionController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _completionController.dispose();
    super.dispose();
  }

  void _triggerCompletionAnimation() {
    _particles.clear();
    final random = Random();
    for (int i = 0; i < 20; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final speed = 2.0 + random.nextDouble() * 4.0;
      _particles.add(Particle(
        x: 0,
        y: 0,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        color: AppColors.moodColors[random.nextInt(AppColors.moodColors.length)],
        size: 3.0 + random.nextDouble() * 4.0,
        maxLife: 20 + random.nextInt(20),
      ));
    }
    _completionController.forward(from: 0.0);
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dismissible(
      key: Key(widget.habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => widget.onDelete(),
      child: GestureDetector(
        onTap: widget.onTap,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.glassDark.withValues(alpha: 0.12)
                          : Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? AppColors.glassBorderDark
                            : AppColors.glassBorderLight,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Custom Checkbox/Completion Circle
                        GestureDetector(
                          onTap: () {
                            if (!widget.isCompleted) {
                              _triggerCompletionAnimation();
                            } else {
                              widget.onToggle();
                            }
                          },
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: widget.isCompleted
                                      ? widget.habit.category.color.withValues(alpha: 0.2)
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: widget.isCompleted
                                        ? widget.habit.category.color
                                        : theme.dividerColor.withValues(alpha: 0.3),
                                    width: 2.5,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    widget.habit.iconEmoji ?? widget.habit.category.defaultEmoji,
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                ),
                              ),
                              if (widget.isCompleted)
                                Positioned(
                                  bottom: -2,
                                  right: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: widget.habit.category.color,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      size: 10,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Title + Description
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.habit.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  decoration: widget.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: widget.isCompleted
                                      ? theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5)
                                      : null,
                                ),
                              ),
                              if (widget.habit.description != null && widget.habit.description!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  widget.habit.description!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  CategoryChip(category: widget.habit.category),
                                  if (widget.habit.reminderTime != null) ...[
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.notifications_active_rounded,
                                      size: 12,
                                      color: theme.colorScheme.primary.withValues(alpha: 0.7),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${widget.habit.reminderTime!.hour.toString().padLeft(2, '0')}:${widget.habit.reminderTime!.minute.toString().padLeft(2, '0')}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.primary.withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Streak Indicator
                        StreakIndicator(
                          streak: widget.currentStreak,
                          compact: true,
                        ),
                        if (widget.onJournal != null && !widget.isCompleted) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              Icons.edit_note_rounded,
                              color: theme.colorScheme.primary.withValues(alpha: 0.8),
                            ),
                            onPressed: widget.onJournal,
                            tooltip: 'Add reflection or mood',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (_completionController.isAnimating)
                Positioned(
                  left: 22,
                  top: 22,
                  child: CustomPaint(
                    painter: ParticlePainter(
                      particles: _particles,
                      animationValue: _completionController.value,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class Particle {
  double x;
  double y;
  double vx;
  double vy;
  Color color;
  double size;
  int life = 0;
  int maxLife;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
    required this.maxLife,
  });

  void update() {
    x += vx;
    y += vy;
    life++;
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;

  ParticlePainter({required this.particles, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var particle in particles) {
      particle.update();
      if (particle.life < particle.maxLife) {
        final lifePercent = particle.life / particle.maxLife;
        paint.color = particle.color.withValues(alpha: 1.0 - lifePercent);
        canvas.drawCircle(
          Offset(particle.x, particle.y),
          particle.size * (1.0 - lifePercent * 0.5),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
