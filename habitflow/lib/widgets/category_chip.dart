import 'package:flutter/material.dart';
import '../models/habit_model.dart';

class CategoryChip extends StatelessWidget {
  final HabitCategory category;
  final bool small;
  final bool selected;
  final VoidCallback? onTap;

  const CategoryChip({super.key, required this.category, this.small = false, this.selected = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (small) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: category.color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(category.icon, size: 12, color: category.color),
            const SizedBox(width: 4),
            Text(category.displayName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: category.color)),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? category.color.withValues(alpha: 0.2) : category.color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? category.color : Colors.transparent, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(category.icon, size: 20, color: category.color),
            const SizedBox(width: 8),
            Text(category.displayName, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: category.color)),
          ],
        ),
      ),
    );
  }
}
