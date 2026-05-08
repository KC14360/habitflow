import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/habit_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/category_chip.dart';

class InitialHabitsScreen extends StatefulWidget {
  const InitialHabitsScreen({super.key});
  @override
  State<InitialHabitsScreen> createState() => _InitialHabitsScreenState();
}

class _InitialHabitsScreenState extends State<InitialHabitsScreen> {
  final Set<int> _selected = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text('Choose Your Habits', style: theme.textTheme.displaySmall),
              const SizedBox(height: 8),
              Text('Pick a few to get started. You can always add more later.', style: theme.textTheme.bodyLarge?.copyWith(color: theme.textTheme.bodySmall?.color)),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: AppConstants.suggestedHabits.length,
                  itemBuilder: (ctx, i) {
                    final habit = AppConstants.suggestedHabits[i];
                    final isSelected = _selected.contains(i);
                    final cat = HabitCategory.values.firstWhere((c) => c.name == habit['category'], orElse: () => HabitCategory.custom);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () => setState(() => isSelected ? _selected.remove(i) : _selected.add(i)),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected ? cat.color.withValues(alpha: 0.1) : theme.cardTheme.color,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: isSelected ? cat.color : theme.dividerColor, width: isSelected ? 2 : 1),
                          ),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 24, height: 24,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: isSelected ? cat.color : Colors.transparent, border: Border.all(color: isSelected ? cat.color : theme.dividerColor, width: 2)),
                                child: isSelected ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                              ),
                              const SizedBox(width: 14),
                              Expanded(child: Text(habit['title']!, style: theme.textTheme.titleMedium)),
                              CategoryChip(category: cat, small: true),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => _finish([]), child: const Text('Skip'))),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _selected.isEmpty ? null : () => _finish(_selected.toList()),
                      child: Text('Add ${_selected.length} Habit${_selected.length == 1 ? '' : 's'}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _finish(List<int> indices) async {
    final auth = context.read<AuthProvider>();
    final habitProvider = context.read<HabitProvider>();
    
    // Use Firebase UID if available, otherwise use 'guest'
    final uid = auth.firebaseUser?.uid ?? 'guest';
    final isPremium = auth.userModel?.isPremium ?? false;
    habitProvider.setUser(uid, isPremium);

    for (final i in indices) {
      final h = AppConstants.suggestedHabits[i];
      final cat = HabitCategory.values.firstWhere((c) => c.name == h['category'], orElse: () => HabitCategory.custom);
      await habitProvider.addHabit(title: h['title']!, category: cat, frequency: HabitFrequency(type: FrequencyType.daily));
    }

    if (auth.isAuthenticated) {
      await auth.completeOnboarding();
    }
    if (mounted) Navigator.pushReplacementNamed(context, '/home');
  }
}
