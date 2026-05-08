import 'package:flutter/material.dart';
import 'models/habit_model.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/initial_habits_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/home/add_habit_screen.dart';
import 'screens/home/edit_habit_screen.dart';
import 'screens/analytics/analytics_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/badges_screen.dart';
import 'screens/premium/premium_screen.dart';
import 'screens/settings/settings_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _buildRoute(const SplashScreen(), settings);
      case '/onboarding':
        return _buildRoute(const OnboardingScreen(), settings);
      case '/login':
        return _buildRoute(const LoginScreen(), settings);
      case '/signup':
        return _buildRoute(const SignupScreen(), settings);
      case '/initial-habits':
        return _buildRoute(const InitialHabitsScreen(), settings);
      case '/home':
        return _buildRoute(const HomeScreen(), settings);
      case '/add-habit':
        return _buildRoute(const AddHabitScreen(), settings);
      case '/edit-habit':
        final habit = settings.arguments as HabitModel;
        return _buildRoute(EditHabitScreen(habit: habit), settings);
      case '/analytics':
        return _buildRoute(const AnalyticsScreen(), settings);
      case '/profile':
        return _buildRoute(const ProfileScreen(), settings);
      case '/badges':
        return _buildRoute(const BadgesScreen(), settings);
      case '/premium':
        return _buildRoute(const PremiumScreen(), settings);
      case '/settings':
        return _buildRoute(const SettingsScreen(), settings);
      default:
        return _buildRoute(
          Scaffold(body: Center(child: Text('Route not found: ${settings.name}'))),
          settings,
        );
    }
  }

  static MaterialPageRoute _buildRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
