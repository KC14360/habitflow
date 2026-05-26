import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../services/insights_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/habit_card.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../../widgets/journal_sheet.dart';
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
      extendBody: true,
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentTab,
        onTap: (i) => setState(() => _currentTab = i),
      ),
      floatingActionButton: _currentTab == 0
          ? Container(
              margin: const EdgeInsets.only(bottom: 60),
              child: FloatingActionButton(
                onPressed: () => Navigator.pushNamed(context, '/add-habit'),
                child: const Icon(Icons.add_rounded, size: 28),
              ),
            )
          : null,
    );
  }
}

class _HabitsTab extends StatefulWidget {
  const _HabitsTab();

  @override
  State<_HabitsTab> createState() => _HabitsTabState();
}

class _HabitsTabState extends State<_HabitsTab> {
  late Timer _clockTimer;
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _currentTime = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  void _showJournalSheet(BuildContext context, HabitProvider hp, String habitId) {
    final habit = hp.habits.firstWhere((h) => h.id == habitId);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: JournalSheet(
          habitTitle: habit.title,
          onSave: (mood, note) async {
            final xp = await hp.toggleCompletion(habitId, moodRating: mood, note: note);
            if (!context.mounted) return;
            if (xp > 0) {
              context.read<GamificationProvider>().addXp(xp);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final hp = context.watch<HabitProvider>();
    final gp = context.watch<GamificationProvider>();
    final todaysHabits = hp.todaysHabits;

    // Generate insights
    final insightData = hp.habits.map((h) => HabitInsightData(
      id: h.id,
      title: h.title,
      currentStreak: hp.getCurrentStreak(h.id),
      longestStreak: hp.getLongestStreak(h.id),
      completionRate: hp.getCompletionRate(h.id),
      totalCompletions: hp.getCompletionDatesForHabit(h.id).length,
      completionDates: hp.getCompletionDatesForHabit(h.id),
      completedToday: hp.isCompletedToday(h.id),
    )).toList();

    final insights = InsightsService.generateInsights(
      habits: insightData,
      userLevel: gp.level,
      userXp: gp.xp,
      xpForNextLevel: gp.xpForNextLevel,
    );

    return SafeArea(
      bottom: false,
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
                          // Greeting + Live Clock
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      Helpers.getGreeting(),
                                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      auth.userModel?.displayName ?? 'User',
                                      style: theme.textTheme.displaySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    Helpers.formatDateDisplay(_currentTime),
                                    style: theme.textTheme.labelLarge?.copyWith(color: AppColors.primary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    Helpers.formatPreciseTime(_currentTime),
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  Text(
                                    Helpers.getTimezoneAbbreviation(_currentTime),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.textTheme.bodySmall?.color,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Progress card with gradient
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6C63FF), Color(0xFF5A52D5), Color(0xFF3D3494)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.calendar_today_rounded, size: 14, color: Colors.white.withValues(alpha: 0.6)),
                                          const SizedBox(width: 6),
                                          Text(
                                            Helpers.formatDateFull(_currentTime),
                                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white60),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        "Today's Progress",
                                        style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${hp.todayCompletedCount}/${todaysHabits.length} habits done',
                                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                                      ),
                                      const SizedBox(height: 12),
                                      if (hp.overallCurrentStreak > 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.local_fire_department_rounded, size: 16, color: AppColors.streakFire),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${hp.overallCurrentStreak} day streak',
                                                style: theme.textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                ProgressRing(
                                  progress: hp.todayCompletionPercentage,
                                  size: 85,
                                  strokeWidth: 8,
                                  color: Colors.white,
                                  child: Text(
                                    '${(hp.todayCompletionPercentage * 100).round()}%',
                                    style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Insight card
                          if (insights.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme.brightness == Brightness.dark
                                    ? AppColors.cardDark
                                    : AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: theme.brightness == Brightness.dark
                                      ? AppColors.dividerDark.withValues(alpha: 0.3)
                                      : AppColors.dividerLight.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(insights.first.emoji, style: const TextStyle(fontSize: 24)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      insights.first.message,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (insights.isNotEmpty) const SizedBox(height: 20),

                          // Section header
                          Row(
                            children: [
                              Text("Today's Habits", style: theme.textTheme.headlineSmall),
                              const Spacer(),
                              if (todaysHabits.isNotEmpty)
                                Text(
                                  '${hp.todayCompletedCount}/${todaysHabits.length}',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                            ],
                          ),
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
                            return TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: Duration(milliseconds: 400 + (i * 80)),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Transform.translate(
                                  offset: Offset(0, 20 * (1 - value)),
                                  child: Opacity(opacity: value, child: child),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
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
                                  onJournal: () => _showJournalSheet(context, hp, habit.id),
                                  onTap: () => Navigator.pushNamed(context, '/edit-habit', arguments: habit),
                                  onDelete: () async {
                                    await hp.deleteHabit(habit.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                        content: Text('${habit.title} deleted'),
                                        action: SnackBarAction(
                                          label: 'Undo',
                                          onPressed: () {
                                            hp.addHabit(
                                              title: habit.title,
                                              category: habit.category,
                                              frequency: habit.frequency,
                                              reminderTime: habit.reminderTime,
                                              description: habit.description,
                                              iconEmoji: habit.iconEmoji,
                                            );
                                          },
                                        ),
                                      ));
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                          childCount: todaysHabits.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
            ),
    );
  }
}
