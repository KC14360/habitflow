import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/badge_widget.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final gp = context.watch<GamificationProvider>();
    final tp = context.watch<ThemeProvider>();
    final user = auth.userModel;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Profile', style: theme.textTheme.displaySmall),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                      child: Text((user?.displayName ?? 'U').substring(0, 1).toUpperCase(), style: theme.textTheme.headlineMedium?.copyWith(color: AppColors.primary)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.displayName ?? 'User', style: theme.textTheme.headlineSmall),
                        Text(user?.email ?? '', style: theme.textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: user?.isPremium == true ? AppColors.premiumGold.withValues(alpha: 0.15) : AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(user?.isPremium == true ? '⭐ Premium' : 'Free Plan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: user?.isPremium == true ? AppColors.premiumGold : AppColors.primary)),
                        ),
                      ],
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Row(children: [
                    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.star_rounded, color: AppColors.primary, size: 24)),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Level ${gp.level}', style: theme.textTheme.headlineSmall),
                      Text('${gp.xp} XP total • ${gp.xpForNextLevel} XP to next level', style: theme.textTheme.bodySmall),
                    ])),
                  ]),
                  const SizedBox(height: 14),
                  ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: gp.levelProgress, minHeight: 8, backgroundColor: AppColors.primary.withValues(alpha: 0.1), color: AppColors.primary)),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Text('Badges', style: theme.textTheme.headlineSmall),
              const Spacer(),
              TextButton(onPressed: () => Navigator.pushNamed(context, '/badges'), child: const Text('See All')),
            ]),
            const SizedBox(height: 8),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: gp.allBadges.length.clamp(0, 6),
                separatorBuilder: (_, index) => const SizedBox(width: 16),
                itemBuilder: (ctx, i) => BadgeWidget(badge: gp.allBadges[i], size: 60),
              ),
            ),
            const SizedBox(height: 24),
            Text('Settings', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            Card(child: Column(children: [
              SwitchListTile(title: const Text('Dark Mode'), secondary: const Icon(Icons.dark_mode_rounded), value: tp.isDarkMode, onChanged: (_) => tp.toggleTheme()),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.workspace_premium_rounded), title: const Text('Premium'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.pushNamed(context, '/premium')),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.settings_rounded), title: const Text('Settings'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.pushNamed(context, '/settings')),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                title: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
                onTap: () async { await auth.signOut(); if (context.mounted) Navigator.pushReplacementNamed(context, '/login'); },
              ),
            ])),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
