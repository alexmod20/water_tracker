import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/constants/app_constants.dart';
import 'package:water_tracker/core/providers/repositories.dart';
import 'package:water_tracker/core/theme/app_theme.dart';
import 'package:water_tracker/features/home/presentation/home_controller.dart';

class GoalScreen extends ConsumerStatefulWidget {
  const GoalScreen({super.key});

  @override
  ConsumerState<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends ConsumerState<GoalScreen> {
  late double _sliderValue;
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    final currentGoal = ref.read(goalRepositoryProvider).getGoal();
    _sliderValue = currentGoal.toDouble();
    _textController = TextEditingController(text: currentGoal.toString());
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onSliderChanged(double value) {
    final rounded =
        (value / AppConstants.goalStepMl).round() * AppConstants.goalStepMl;
    setState(() {
      _sliderValue = rounded.toDouble();
      _textController.text = rounded.toString();
    });
  }

  void _onTextChanged(String value) {
    final parsed = int.tryParse(value);
    if (parsed != null) {
      final clamped = parsed.clamp(
        AppConstants.minGoalMl,
        AppConstants.maxGoalMl,
      );
      setState(() {
        _sliderValue = clamped.toDouble();
      });
    }
  }

  void _saveGoal() async {
    await ref.read(goalRepositoryProvider).setGoal(_sliderValue.toInt());
    ref.read(homeControllerProvider.notifier).refresh();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Daily goal updated!'),
          backgroundColor: AppColors.freshMintGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Daily Goal'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Adjust the slider or manually enter your personal hydration target.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.slateText),
            ),
            const SizedBox(height: 40),

            // Big number display
            Center(
              child: Column(
                children: [
                  Text(
                    '${_sliderValue.toInt()}',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: 56,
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
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Slider
            Row(
              children: [
                Text(
                  '${AppConstants.minGoalMl}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: AppColors.slateText,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _sliderValue,
                    min: AppConstants.minGoalMl.toDouble(),
                    max: AppConstants.maxGoalMl.toDouble(),
                    divisions:
                        (AppConstants.maxGoalMl - AppConstants.minGoalMl) ~/
                        AppConstants.goalStepMl,
                    onChanged: _onSliderChanged,
                  ),
                ),
                Text(
                  '${AppConstants.maxGoalMl}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: AppColors.slateText,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Manual Input
            Text(
              'Or enter manually',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: AppColors.slateText),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _textController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: _onTextChanged,
              decoration: const InputDecoration(
                suffixText: 'ml',
                hintText: 'Enter goal in ml',
              ),
            ),

            const Spacer(),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveGoal,
                child: const Text('Save Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
