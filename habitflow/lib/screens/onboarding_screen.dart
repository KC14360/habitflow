import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../services/local_storage_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _pages = [
    {'icon': Icons.track_changes_rounded, 'title': 'Track Your Habits', 'subtitle': 'Create and manage habits that matter. Set daily, weekly, or custom frequencies.', 'color': AppColors.primary},
    {'icon': Icons.local_fire_department_rounded, 'title': 'Build Streaks', 'subtitle': 'Stay consistent and watch your streaks grow. Earn XP and unlock badges.', 'color': AppColors.streakFireHot},
    {'icon': Icons.insights_rounded, 'title': 'Analyze Progress', 'subtitle': 'Beautiful charts and heatmaps to visualize your journey to better habits.', 'color': AppColors.success},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(onPressed: _goToLogin, child: const Text('Skip')),
            ),
            // Pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (ctx, i) {
                  final page = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 140, height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: [(page['color'] as Color).withValues(alpha: 0.15), (page['color'] as Color).withValues(alpha: 0.05)]),
                          ),
                          child: Icon(page['icon'] as IconData, size: 64, color: page['color'] as Color),
                        ),
                        const SizedBox(height: 48),
                        Text(page['title'] as String, style: theme.textTheme.displaySmall, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        Text(page['subtitle'] as String, style: theme.textTheme.bodyLarge?.copyWith(color: theme.textTheme.bodySmall?.color), textAlign: TextAlign.center),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: _currentPage == i ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _currentPage == _pages.length - 1 ? _goToLogin : () => _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                  child: Text(_currentPage == _pages.length - 1 ? 'Get Started' : 'Next'),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _goToLogin() async {
    await LocalStorageService().setHasSeenOnboarding(true);
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }
}
