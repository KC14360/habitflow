import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/habit_card.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/empty_state.dart';
import '../analytics/analytics_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final auth = context.read<AuthProvider>();
      if (auth.firebaseUser != null) {
        final hp = context.read<HabitProvider>();
        hp.setUser(auth.firebaseUser!.uid, auth.userModel?.isPremium ?? false);
        final gp = context.read<GamificationProvider>();
        gp.setUser(auth.firebaseUser!.uid, auth.userModel?.xp ?? 0, auth.userModel?.level ?? 1, auth.userModel?.unlockedBadges ?? []);
        context.read<AnalyticsProvider>().setUser(auth.firebaseUser!.uid);
      } else {
        // Guest mode
        final hp = context.read<HabitProvider>();
        hp.setUser('guest', true);
        final gp = context.read<GamificationProvider>();
        gp.setUser('guest', 0, 1, []);
        context.read<AnalyticsProvider>().setUser('guest');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentTab,
        children: const [_HabitsTab(), AnalyticsScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: Theme.of(context).dividerColor, width: 0.5))),
        child: BottomNavigationBar(
          currentIndex: _currentTab,
          onTap: (i) => setState(() => _currentTab = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Today'),
            BottomNavigationBarItem(icon: Icon(Icons.insights_rounded), label: 'Analytics'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
      floatingActionButton: _currentTab == 0 ? FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add-habit'),
        child: const Icon(Icons.add_rounded, size: 28),
      ) : null,
    );
  }
}

class _HabitsTab extends StatelessWidget {
  const _HabitsTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final hp = context.watch<HabitProvider>();
    final todaysHabits = hp.todaysHabits;

    return SafeArea(
      child: hp.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: hp.loadHabits,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Greeting + Date
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(Helpers.getGreeting(), style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color)),
                                  const SizedBox(height: 4),
                                  Text(auth.userModel?.displayName ?? 'User', style: theme.textTheme.displaySmall),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(Helpers.formatDateDisplay(DateTime.now()), style: theme.textTheme.labelLarge?.copyWith(color: AppColors.primary)),
                                  const SizedBox(height: 2),
                                  Text(Helpers.formatTime(DateTime.now()), style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Progress card
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(Helpers.formatDateFull(DateTime.now()), style: theme.textTheme.bodySmall?.copyWith(color: Colors.white60)),
                                      const SizedBox(height: 4),
                                      Text("Today's Progress", style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                                      const SizedBox(height: 4),
                                      Text('${hp.todayCompletedCount}/${todaysHabits.length} habits done', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                                      const SizedBox(height: 12),
                                      if (hp.overallCurrentStreak > 0)
                                        Row(children: [
                                          const Icon(Icons.local_fire_department_rounded, size: 18, color: AppColors.streakFire),
                                          const SizedBox(width: 4),
                                          Text('${hp.overallCurrentStreak} day streak', style: theme.textTheme.labelLarge?.copyWith(color: Colors.white)),
                                        ]),
                                    ],
                                  ),
                                ),
                                ProgressRing(
                                  progress: hp.todayCompletionPercentage,
                                  size: 80,
                                  strokeWidth: 8,
                                  color: Colors.white,
                                  child: Text('${(hp.todayCompletionPercentage * 100).round()}%', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text("Today's Habits", style: theme.textTheme.headlineSmall),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                  if (todaysHabits.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.add_task_rounded,
                        title: 'No habits yet',
                        subtitle: 'Create your first habit and start building consistency!',
                        actionLabel: 'Add Habit',
                        onAction: () => Navigator.pushNamed(context, '/add-habit'),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) {
                            final habit = todaysHabits[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: HabitCard(
                                habit: habit,
                                isCompleted: hp.isCompletedToday(habit.id),
                                currentStreak: hp.getCurrentStreak(habit.id),
                                onToggle: () async {
                                  final xp = await hp.toggleCompletion(habit.id);
                                  if (!context.mounted) return;
                                  if (xp > 0) {
                                    context.read<GamificationProvider>().addXp(xp);
                                  } else if (xp < 0) {
                                    context.read<GamificationProvider>().removeXp(-xp);
                                  }
                                },
                                onTap: () => Navigator.pushNamed(context, '/edit-habit', arguments: habit),
                                onDelete: () async {
                                  await hp.deleteHabit(habit.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${habit.title} deleted'), action: SnackBarAction(label: 'Undo', onPressed: () {
                                      hp.addHabit(title: habit.title, category: habit.category, frequency: habit.frequency, reminderTime: habit.reminderTime);
                                    })));
                                  }
                                },
                              ),
                            );
                          },
                          childCount: todaysHabits.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
    );
  }
}
