import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});
  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  bool _isYearly = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF1A1A2E), Color(0xFF16213E)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Close button
                Align(alignment: Alignment.topRight, child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context))),
                const SizedBox(height: 8),
                // Crown
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [AppColors.premiumGradientStart, AppColors.premiumGradientEnd])),
                  child: const Icon(Icons.workspace_premium_rounded, size: 44, color: Colors.white),
                ),
                const SizedBox(height: 20),
                Text('Go Premium', style: theme.textTheme.displaySmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 8),
                Text('Unlock the full HabitFlow experience', style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white70)),
                const SizedBox(height: 32),
                // Features
                ..._features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: AppColors.premiumGold.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                        child: Icon(f['icon'] as IconData, color: AppColors.premiumGold, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(f['title'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                            Text(f['subtitle'] as String, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 24),
                // Plan toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      _planTab('Monthly', '\$4.99/mo', !_isYearly, () => setState(() => _isYearly = false)),
                      _planTab('Yearly', '\$29.99/yr', _isYearly, () => setState(() => _isYearly = true)),
                    ],
                  ),
                ),
                if (_isYearly) Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Save 50% with yearly plan!', style: TextStyle(color: AppColors.premiumGold, fontSize: 13, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 28),
                // Subscribe button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment gateway integration coming soon!')));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.premiumGold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 18)),
                    child: Text('Subscribe — ${_isYearly ? '\$29.99/year' : '\$4.99/month'}'),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Cancel anytime. No commitment.', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
                const SizedBox(height: 16),
                TextButton(onPressed: () => Navigator.pop(context), child: Text('Maybe Later', style: TextStyle(color: Colors.white.withValues(alpha: 0.6)))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _planTab(String label, String price, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.premiumGold : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(label, style: TextStyle(color: selected ? Colors.black : Colors.white70, fontWeight: FontWeight.w600, fontSize: 14)),
              Text(price, style: TextStyle(color: selected ? Colors.black : Colors.white54, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  static const _features = [
    {'icon': Icons.all_inclusive_rounded, 'title': 'Unlimited Habits', 'subtitle': 'Track as many habits as you want'},
    {'icon': Icons.insights_rounded, 'title': 'Advanced Analytics', 'subtitle': 'Deep insights into your patterns'},
    {'icon': Icons.notifications_active_rounded, 'title': 'Custom Reminders', 'subtitle': 'Smart reminders for each habit'},
    {'icon': Icons.palette_rounded, 'title': 'Premium Themes', 'subtitle': 'Customize your app appearance'},
    {'icon': Icons.cloud_sync_rounded, 'title': 'Cloud Sync', 'subtitle': 'Seamless sync across devices'},
    {'icon': Icons.block_rounded, 'title': 'No Ads', 'subtitle': 'Distraction-free experience'},
  ];
}
