import 'package:flutter/material.dart';
import '../utils/constants.dart';

class MoodSelector extends StatelessWidget {
  final int? selectedMood;
  final ValueChanged<int> onMoodSelected;

  const MoodSelector({
    super.key,
    required this.selectedMood,
    required this.onMoodSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(AppConstants.moodEmojis.length, (index) {
            final moodRating = index + 1;
            final isSelected = selectedMood == moodRating;
            final emoji = AppConstants.moodEmojis[index];
            final moodColor = AppColors.moodColors[index];

            return GestureDetector(
              onTap: () => onMoodSelected(moodRating),
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected 
                          ? moodColor.withValues(alpha: 0.2)
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? moodColor : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: AnimatedScale(
                      scale: isSelected ? 1.3 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: selectedMood != null
              ? Text(
                  AppConstants.moodLabels[selectedMood! - 1],
                  key: ValueKey<int>(selectedMood!),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.moodColors[selectedMood! - 1],
                    fontWeight: FontWeight.bold,
                  ),
                )
              : Text(
                  'How do you feel after completing this?',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
        ),
      ],
    );
  }
}
