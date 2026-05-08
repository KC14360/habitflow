import 'package:flutter/material.dart';
import '../models/badge_model.dart';

class BadgeWidget extends StatelessWidget {
  final AppBadge badge;
  final double size;
  final VoidCallback? onTap;

  const BadgeWidget({super.key, required this.badge, this.size = 72, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: size, height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: badge.isUnlocked
                  ? LinearGradient(colors: [badge.color, badge.color.withValues(alpha: 0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight)
                  : null,
              color: badge.isUnlocked ? null : theme.dividerColor.withValues(alpha: 0.3),
              boxShadow: badge.isUnlocked
                  ? [BoxShadow(color: badge.color.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))]
                  : null,
            ),
            child: Icon(badge.icon, size: size * 0.45, color: badge.isUnlocked ? Colors.white : theme.textTheme.bodySmall?.color?.withValues(alpha: 0.4)),
          ),
          const SizedBox(height: 8),
          Text(badge.title, style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: badge.isUnlocked ? null : theme.textTheme.bodySmall?.color), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
