import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:water_tracker/core/providers/repositories.dart';
import 'package:water_tracker/core/providers/theme_provider.dart';
import 'package:water_tracker/core/theme/app_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late String _userName;

  @override
  void initState() {
    super.initState();
    _userName = ref.read(userSettingsRepositoryProvider).getUserName();
  }

  Future<void> _editName() async {
    final controller = TextEditingController(text: _userName);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Your Name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'What should we call you?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.slateText)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      final name = result.isEmpty ? 'You' : result;
      await ref.read(userSettingsRepositoryProvider).setUserName(name);
      setState(() => _userName = name);
    }
  }

  Future<void> _showAppearanceDialog() async {
    final current = ref.read(themeModeProvider);
    await showDialog<void>(
      context: context,
      builder: (context) {
        ThemeMode selected = current;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Appearance'),
            content: RadioGroup<ThemeMode>(
              groupValue: selected,
              onChanged: (v) => setDialogState(() => selected = v ?? selected),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  RadioListTile<ThemeMode>(
                    title: Text('System default'),
                    value: ThemeMode.system,
                  ),
                  RadioListTile<ThemeMode>(
                    title: Text('Light'),
                    value: ThemeMode.light,
                  ),
                  RadioListTile<ThemeMode>(
                    title: Text('Dark'),
                    value: ThemeMode.dark,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.slateText),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  ref.read(themeModeProvider.notifier).setMode(selected);
                  Navigator.pop(context);
                },
                child: const Text('Apply'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final goalMl = ref.read(goalRepositoryProvider).getGoal();
    final reminders = ref.read(reminderRepositoryProvider).getReminderSettings();
    final remindersLabel = (reminders?.isEnabled ?? false)
        ? 'Every ${reminders!.intervalMinutes} min'
        : 'Disabled';
    final themeMode = ref.watch(themeModeProvider);
    final appearanceLabel = themeMode == ThemeMode.light
        ? 'Light'
        : themeMode == ThemeMode.dark
            ? 'Dark'
            : 'System default';

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: [
          _SettingsTile(
            icon: Icons.person_outline_rounded,
            title: 'Your Name',
            subtitle: _userName,
            onTap: _editName,
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.flag_outlined,
            title: 'Daily Goal',
            subtitle: goalMl >= 1000
                ? '${(goalMl / 1000).toStringAsFixed(1)} L per day'
                : '$goalMl ml per day',
            onTap: () => context.push('/goal'),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Reminders',
            subtitle: remindersLabel,
            onTap: () => context.push('/reminders'),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.history,
            title: 'History',
            subtitle: 'View your hydration history',
            onTap: () => context.push('/history'),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.tune_rounded,
            title: 'Quick-Add Presets',
            subtitle: 'Customize your 3 preset amounts',
            onTap: () async {
              await context.push('/presets');
              setState(() {});
            },
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: appearanceLabel,
            onTap: _showAppearanceDialog,
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.softMistBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.oceanSkyBlue, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.slateText, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
