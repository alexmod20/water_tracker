import 'package:go_router/go_router.dart';
import 'package:water_tracker/features/settings/data/repositories/hive_user_settings_repository.dart';
import 'package:water_tracker/features/goal/presentation/goal_screen.dart';
import 'package:water_tracker/features/history/presentation/history_screen.dart';
import 'package:water_tracker/features/home/presentation/home_screen.dart';
import 'package:water_tracker/features/onboarding/presentation/onboarding_screen.dart';
import 'package:water_tracker/features/reminders/presentation/reminders_screen.dart';
import 'package:water_tracker/features/settings/presentation/presets_screen.dart';
import 'package:water_tracker/features/settings/presentation/settings_screen.dart';

final _userSettingsRepo = HiveUserSettingsRepository();

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final isOnboarding = state.matchedLocation == '/onboarding';
    final hasCompleted = _userSettingsRepo.hasCompletedOnboarding();
    if (!hasCompleted && !isOnboarding) return '/onboarding';
    if (hasCompleted && isOnboarding) return '/';
    return null;
  },
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/goal', builder: (context, state) => const GoalScreen()),
    GoRoute(
      path: '/reminders',
      builder: (context, state) => const RemindersScreen(),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/presets',
      builder: (context, state) => const PresetsScreen(),
    ),
  ],
);
