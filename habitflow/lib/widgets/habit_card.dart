import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../utils/constants.dart';
import 'category_chip.dart';
import 'streak_indicator.dart';

class HabitCard extends StatefulWidget {
  final HabitModel habit;
  final bool isCompleted;
  final int currentStreak;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const HabitCard({super.key, required this.habit, required this.isCompleted, required this.currentStreak, required this.onToggle, required this.onTap, required this.onDelete});

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 200), vsync: this);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder2(
      listenable: _scaleAnimation,
      builder: (context, child) => Transform.scale(scale: _scaleAnimation.value, child: child),
      child: Dismissible(
        key: Key(widget.habit.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => widget.onDelete(),
        background: Container(
          alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.delete_rounded, color: AppColors.error, size: 28),
        ),
        child: GestureDetector(
          onTapDown: (_) => _controller.forward(),
          onTapUp: (_) { _controller.reverse(); widget.onTap(); },
          onTapCancel: () => _controller.reverse(),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onToggle,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300), curve: Curves.easeInOut,
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isCompleted ? widget.habit.category.color : Colors.transparent,
                        border: Border.all(color: widget.isCompleted ? widget.habit.category.color : theme.dividerColor, width: 2),
                      ),
                      child: widget.isCompleted ? const Icon(Icons.check_rounded, size: 18, color: Colors.white) : null,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.habit.title, style: theme.textTheme.titleMedium?.copyWith(
                          decoration: widget.isCompleted ? TextDecoration.lineThrough : null,
                          color: widget.isCompleted ? theme.textTheme.bodySmall?.color : null,
                        )),
                        const SizedBox(height: 6),
                        Row(children: [
                          CategoryChip(category: widget.habit.category, small: true),
                          if (widget.habit.reminderTime != null) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.notifications_active_rounded, size: 14, color: theme.textTheme.bodySmall?.color),
                            const SizedBox(width: 2),
                            Text('${widget.habit.reminderTime!.hour.toString().padLeft(2, '0')}:${widget.habit.reminderTime!.minute.toString().padLeft(2, '0')}', style: theme.textTheme.bodySmall),
                          ],
                        ]),
                      ],
                    ),
                  ),
                  if (widget.currentStreak > 0) StreakIndicator(streak: widget.currentStreak, compact: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedBuilder2 extends AnimatedWidget {
  final Widget Function(BuildContext, Widget?) builder;
  final Widget? child;
  const AnimatedBuilder2({super.key, required super.listenable, required this.builder, this.child});
  @override
  Widget build(BuildContext context) => builder(context, child);
}
