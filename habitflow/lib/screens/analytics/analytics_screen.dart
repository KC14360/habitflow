import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/habit_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/stats_card.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _isWeekly = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAnalytics();
  }

  void _loadAnalytics() {
    final hp = context.read<HabitProvider>();
    final ap = context.read<AnalyticsProvider>();
    final data = hp.habits.map((h) => {
      'id': h.id,
      'title': h.title,
      'dates': hp.getCompletionDatesForHabit(h.id),
      'createdAt': h.createdAt,
      'isScheduledToday': h.frequency.isScheduledForDay(DateTime.now()),
    }).toList();
    ap.loadAnalytics(data);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ap = context.watch<AnalyticsProvider>();
    final hp = context.watch<HabitProvider>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Analytics', style: theme.textTheme.displaySmall),
            const SizedBox(height: 20),
            // Quick stats
            Row(
              children: [
                Expanded(child: StatsCard(title: 'Today', value: '${(ap.dailyCompletionPct * 100).round()}%', icon: Icons.today_rounded, color: AppColors.primary)),
                const SizedBox(width: 10),
                Expanded(child: StatsCard(title: 'Best Streak', value: '${hp.habits.isEmpty ? 0 : hp.habits.map((h) => hp.getLongestStreak(h.id)).reduce((a, b) => a > b ? a : b)}', icon: Icons.local_fire_department_rounded, color: AppColors.streakFireHot)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: StatsCard(title: 'Active Habits', value: '${hp.habits.length}', icon: Icons.track_changes_rounded, color: AppColors.success)),
                const SizedBox(width: 10),
                Expanded(child: StatsCard(title: 'Total Done', value: '${hp.habits.fold<int>(0, (sum, h) => sum + hp.getCompletionDatesForHabit(h.id).length)}', icon: Icons.check_circle_rounded, color: AppColors.info)),
              ],
            ),
            const SizedBox(height: 24),
            // Chart toggle
            Row(
              children: [
                Text('Progress', style: theme.textTheme.headlineSmall),
                const Spacer(),
                SegmentedButton<bool>(
                  segments: const [ButtonSegment(value: true, label: Text('Week')), ButtonSegment(value: false, label: Text('Month'))],
                  selected: {_isWeekly},
                  onSelectionChanged: (v) => setState(() => _isWeekly = v.first),
                  style: ButtonStyle(visualDensity: VisualDensity.compact),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Bar chart
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: hp.habits.length.toDouble().clamp(1, double.infinity),
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, m) {
                      if (_isWeekly) {
                        final date = DateTime.now().subtract(Duration(days: 6 - v.toInt()));
                        final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                        final label = days[date.weekday - 1];
                        return Padding(padding: const EdgeInsets.only(top: 8), child: Text(label, style: theme.textTheme.labelSmall));
                      }
                      final date = DateTime.now().subtract(Duration(days: 29 - v.toInt()));
                      return Padding(padding: const EdgeInsets.only(top: 8), child: Text('${date.day}', style: theme.textTheme.labelSmall));
                    })),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  barGroups: _isWeekly
                      ? List.generate(7, (i) => BarChartGroupData(x: i, barRods: [
                          BarChartRodData(toY: (ap.weeklyData[i] ?? 0).toDouble(), color: AppColors.primary, width: 20, borderRadius: const BorderRadius.vertical(top: Radius.circular(6))),
                        ]))
                      : List.generate(30, (i) {
                          final date = Helpers.formatDate(DateTime.now().subtract(Duration(days: 29 - i)));
                          return BarChartGroupData(x: i, barRods: [
                            BarChartRodData(toY: (ap.monthlyData[date] ?? 0).toDouble(), color: AppColors.primary.withValues(alpha: 0.7), width: 6, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
                          ]);
                        }),
                ),
              ),
            ),
            const SizedBox(height: 28),
            // Heatmap
            Text('Completion Heatmap', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('Last 90 days', style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            _buildHeatmap(context, ap),
            const SizedBox(height: 28),
            // Habit breakdown
            Text('Habit Breakdown', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            ...ap.habitBreakdown.map((item) => _BreakdownTile(title: item['title'], rate: item['rate'], streak: item['streak'], total: item['totalCompletions'])),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildHeatmap(BuildContext context, AnalyticsProvider ap) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isDark = theme.brightness == Brightness.dark;

    return Wrap(
      spacing: 3, runSpacing: 3,
      children: List.generate(90, (i) {
        final date = Helpers.formatDate(now.subtract(Duration(days: 89 - i)));
        final value = ap.heatmapData[date] ?? 0;
        Color color;
        if (value == 0) {
          color = isDark ? AppColors.surfaceDark : AppColors.dividerLight;
        } else if (value < 0.33) {
          color = AppColors.primary.withValues(alpha: 0.25);
        } else if (value < 0.66) {
          color = AppColors.primary.withValues(alpha: 0.55);
        } else {
          color = AppColors.primary;
        }
        return Tooltip(
          message: '$date: ${(value * 100).round()}%',
          child: Container(width: 14, height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        );
      }),
    );
  }
}

class _BreakdownTile extends StatelessWidget {
  final String title;
  final double rate;
  final int streak;
  final int total;
  const _BreakdownTile({required this.title, required this.rate, required this.streak, required this.total});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                Text('${rate.round()}%', style: theme.textTheme.titleLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: rate / 100, minHeight: 6, backgroundColor: AppColors.primary.withValues(alpha: 0.1), color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.local_fire_department_rounded, size: 14, color: AppColors.streakFireHot),
                Text(' $streak day streak', style: theme.textTheme.bodySmall),
                const Spacer(),
                Text('$total completions', style: theme.textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
