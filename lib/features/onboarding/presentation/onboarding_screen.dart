import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:water_tracker/core/constants/app_constants.dart';
import 'package:water_tracker/core/providers/repositories.dart';
import 'package:water_tracker/core/theme/app_theme.dart';
import 'package:water_tracker/features/reminders/domain/entities/reminder_settings.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  // Step 1 — Name
  final _nameController = TextEditingController();

  // Step 2 — Goal
  double _goalMl = AppConstants.defaultGoalMl.toDouble();

  // Step 3 — Reminders
  bool _remindersEnabled = false;
  int _reminderInterval = 60;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _completeOnboarding() async {
    if (_remindersEnabled) {
      final settings = ReminderSettings(
        intervalMinutes: _reminderInterval,
        wakeUpTime: '07:00',
        bedTime: '22:00',
        isEnabled: true,
      );
      await ref.read(reminderRepositoryProvider).saveReminderSettings(settings);
    }
    await ref.read(userSettingsRepositoryProvider).setOnboardingComplete();
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Progress dots
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final isActive = i == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: isActive ? 32 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.oceanSkyBlue
                            : AppColors.silverDivider,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),

              // Pages
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  children: [
                    _NameStep(
                      controller: _nameController,
                      onNameChanged: (name) => ref
                          .read(userSettingsRepositoryProvider)
                          .setUserName(name.isEmpty ? 'You' : name),
                    ),
                    _GoalStep(
                      goalMl: _goalMl,
                      onGoalChanged: (value) {
                        final rounded =
                            (value / AppConstants.goalStepMl).round() *
                            AppConstants.goalStepMl;
                        setState(() => _goalMl = rounded.toDouble());
                        ref.read(goalRepositoryProvider).setGoal(rounded);
                      },
                    ),
                    _RemindersStep(
                      enabled: _remindersEnabled,
                      interval: _reminderInterval,
                      onToggle: (v) => setState(() => _remindersEnabled = v),
                      onIntervalChanged: (v) =>
                          setState(() => _reminderInterval = v),
                    ),
                  ],
                ),
              ),

              // Navigation row
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  children: [
                    if (_currentPage > 0) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previousPage,
                          child: const Text('Back'),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _currentPage == 2
                            ? _completeOnboarding
                            : _nextPage,
                        child: Text(
                          _currentPage == 2 ? 'Get Started' : 'Continue',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Step 1: Name ─────────────────────────────────────────────────────────────

class _NameStep extends StatelessWidget {
  const _NameStep({
    required this.controller,
    required this.onNameChanged,
  });

  final TextEditingController controller;
  final void Function(String) onNameChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 32),
          const Icon(
            Icons.water_drop_rounded,
            size: 80,
            color: AppColors.oceanSkyBlue,
          ),
          const SizedBox(height: 24),
          Text(
            'Welcome to\nAquaFlow',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontSize: 32,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Stay hydrated, stay healthy.\nLet\'s personalise your experience.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.slateText,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          TextField(
            controller: controller,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [LengthLimitingTextInputFormatter(30)],
            decoration: const InputDecoration(
              labelText: 'Your Name',
              hintText: 'What should we call you?',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            onChanged: onNameChanged,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Step 2: Goal ──────────────────────────────────────────────────────────────

class _GoalStep extends StatelessWidget {
  const _GoalStep({required this.goalMl, required this.onGoalChanged});

  final double goalMl;
  final void Function(double) onGoalChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.flag_rounded,
            size: 64,
            color: AppColors.oceanSkyBlue,
          ),
          const SizedBox(height: 24),
          Text(
            'Set Your Daily Goal',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontSize: 28,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'How much water do you want to drink each day?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.slateText,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          Text(
            '${goalMl.toInt()}',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontSize: 64,
              fontWeight: FontWeight.w800,
              color: AppColors.oceanSkyBlue,
            ),
          ),
          Text(
            'ml per day',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.slateText,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Text(
                '${AppConstants.minGoalMl}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Expanded(
                child: Slider(
                  value: goalMl,
                  min: AppConstants.minGoalMl.toDouble(),
                  max: AppConstants.maxGoalMl.toDouble(),
                  divisions:
                      (AppConstants.maxGoalMl - AppConstants.minGoalMl) ~/
                      AppConstants.goalStepMl,
                  onChanged: onGoalChanged,
                ),
              ),
              Text(
                '${AppConstants.maxGoalMl}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Step 3: Reminders ─────────────────────────────────────────────────────────

class _RemindersStep extends StatelessWidget {
  const _RemindersStep({
    required this.enabled,
    required this.interval,
    required this.onToggle,
    required this.onIntervalChanged,
  });

  final bool enabled;
  final int interval;
  final void Function(bool) onToggle;
  final void Function(int) onIntervalChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 32),
          const Icon(
            Icons.notifications_active_rounded,
            size: 64,
            color: AppColors.oceanSkyBlue,
          ),
          const SizedBox(height: 24),
          Text(
            'Stay on Track',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontSize: 28,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Get friendly reminders to drink water throughout the day.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.slateText,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          SwitchListTile(
            value: enabled,
            onChanged: onToggle,
            title: const Text('Enable Reminders'),
            subtitle: const Text('Tap the bell, stay hydrated'),
            activeThumbColor: AppColors.oceanSkyBlue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            tileColor: Theme.of(context).colorScheme.surfaceContainerLow,
          ),
          if (enabled) ...[
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'REMINDER FREQUENCY',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateText,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                AppConstants.presetFrequenciesMinutes.length,
                (i) {
                  final freq = AppConstants.presetFrequenciesMinutes[i];
                  final isSelected = interval == freq;
                  return ChoiceChip(
                    label: Text(AppConstants.presetFrequencyLabels[i]),
                    selected: isSelected,
                    selectedColor: AppColors.oceanSkyBlue,
                    backgroundColor: AppColors.softMistBlue,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.pureWhite
                          : AppColors.charcoalInk,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (_) => onIntervalChanged(freq),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
