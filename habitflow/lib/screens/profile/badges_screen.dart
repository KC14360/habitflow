import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/gamification_provider.dart';
import '../../widgets/badge_widget.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gp = context.watch<GamificationProvider>();
    final unlocked = gp.unlockedBadges;
    final locked = gp.lockedBadges;

    return Scaffold(
      appBar: AppBar(title: const Text('Badges')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Unlocked (${unlocked.length})', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            if (unlocked.isEmpty)
              Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Complete habits to unlock badges!', style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color))))
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.8, mainAxisSpacing: 16, crossAxisSpacing: 16),
                itemCount: unlocked.length,
                itemBuilder: (ctx, i) => BadgeWidget(
                  badge: unlocked[i],
                  onTap: () => _showBadgeDialog(context, unlocked[i]),
                ),
              ),
            const SizedBox(height: 28),
            Text('Locked (${locked.length})', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.8, mainAxisSpacing: 16, crossAxisSpacing: 16),
              itemCount: locked.length,
              itemBuilder: (ctx, i) => BadgeWidget(
                badge: locked[i],
                onTap: () => _showBadgeDialog(context, locked[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBadgeDialog(BuildContext context, badge) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(badge.title),
        content: Text(badge.description),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
  }
}
