import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/constants/app_constants.dart';
import 'package:water_tracker/core/database/hive_service.dart';
import 'package:water_tracker/core/notifications/notification_service.dart';
import 'package:water_tracker/core/theme/app_theme.dart';
import 'package:water_tracker/features/reminders/domain/reminder_settings.dart';

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  late bool _isEnabled;
  late int _selectedFrequencyMinutes;
  late TimeOfDay _wakeUpTime;
  late TimeOfDay _bedTime;
  bool _isCustom = false;
  late int _customHours;
  late int _customMinutes;

  @override
  void initState() {
    super.initState();
    final settings = HiveService.getReminderSettings();
    _isEnabled = settings?.isEnabled ?? false;
    _selectedFrequencyMinutes = settings?.intervalMinutes ?? 60;
    _wakeUpTime = _parseTime(settings?.wakeUpTime ?? '07:00');
    _bedTime = _parseTime(settings?.bedTime ?? '22:00');

    // Check if current frequency is a preset
    _isCustom = !AppConstants.presetFrequenciesMinutes.contains(
      _selectedFrequencyMinutes,
    );
    _customHours = _selectedFrequencyMinutes ~/ 60;
    _customMinutes = _selectedFrequencyMinutes % 60;
  }

  TimeOfDay _parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _formatTimeOfDay(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _formatTimeLabel(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:${time.minute.toString().padLeft(2, '0')} $period';
  }

  void _saveSettings() async {
    final settings = ReminderSettings(
      intervalMinutes: _selectedFrequencyMinutes,
      wakeUpTime: _formatTimeOfDay(_wakeUpTime),
      bedTime: _formatTimeOfDay(_bedTime),
      isEnabled: _isEnabled,
    );
    await HiveService.saveReminderSettings(settings);

    if (_isEnabled) {
      await NotificationService.requestPermission();
      await NotificationService.scheduleReminders(settings);
    } else {
      await NotificationService.cancelAll();
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Reminder settings saved!'),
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
        title: const Text('Reminders'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Enable toggle
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_rounded,
                          color: AppColors.oceanSkyBlue,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Enable Reminders',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    Switch(
                      value: _isEnabled,
                      activeThumbColor: AppColors.oceanSkyBlue,
                      onChanged: (v) => setState(() => _isEnabled = v),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Frequency Selection
            Text(
              'FREQUENCY',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...List.generate(AppConstants.presetFrequenciesMinutes.length, (
                  i,
                ) {
                  final freq = AppConstants.presetFrequenciesMinutes[i];
                  final isSelected =
                      !_isCustom && _selectedFrequencyMinutes == freq;
                  return ChoiceChip(
                    label: Text(AppConstants.presetFrequencyLabels[i]),
                    selected: isSelected,
                    selectedColor: AppColors.oceanSkyBlue,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.pureWhite
                          : AppColors.charcoalInk,
                      fontWeight: FontWeight.w600,
                    ),
                    backgroundColor: AppColors.softMistBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (_) {
                      setState(() {
                        _isCustom = false;
                        _selectedFrequencyMinutes = freq;
                      });
                    },
                  );
                }),
                ChoiceChip(
                  label: const Text('Custom'),
                  selected: _isCustom,
                  selectedColor: AppColors.oceanSkyBlue,
                  labelStyle: TextStyle(
                    color: _isCustom
                        ? AppColors.pureWhite
                        : AppColors.charcoalInk,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: AppColors.softMistBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (_) {
                    setState(() {
                      _isCustom = true;
                    });
                  },
                ),
              ],
            ),

            // Custom Frequency Picker
            if (_isCustom) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Custom Frequency',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Reminders will occur every ${_customHours}h ${_customMinutes}min',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.slateText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hours',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                const SizedBox(height: 4),
                                DropdownButtonFormField<int>(
                                  initialValue: _customHours,
                                  items: List.generate(
                                    5,
                                    (i) => DropdownMenuItem(
                                      value: i,
                                      child: Text('$i'),
                                    ),
                                  ),
                                  onChanged: (v) {
                                    setState(() {
                                      _customHours = v ?? 0;
                                      _selectedFrequencyMinutes =
                                          _customHours * 60 + _customMinutes;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Minutes',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                const SizedBox(height: 4),
                                DropdownButtonFormField<int>(
                                  initialValue: _customMinutes,
                                  items: [0, 15, 30, 45]
                                      .map(
                                        (m) => DropdownMenuItem(
                                          value: m,
                                          child: Text('$m'),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    setState(() {
                                      _customMinutes = v ?? 0;
                                      _selectedFrequencyMinutes =
                                          _customHours * 60 + _customMinutes;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Sleep Schedule
            Text(
              'SLEEP SCHEDULE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'No reminders will be sent during sleep hours.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _TimeTile(
                    label: 'Wake Up',
                    icon: Icons.wb_sunny_rounded,
                    color: AppColors.warmSunsetAmber,
                    time: _formatTimeLabel(_wakeUpTime),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _wakeUpTime,
                      );
                      if (picked != null) {
                        setState(() => _wakeUpTime = picked);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeTile(
                    label: 'Bedtime',
                    icon: Icons.nightlight_rounded,
                    color: AppColors.deepAzure,
                    time: _formatTimeLabel(_bedTime),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _bedTime,
                      );
                      if (picked != null) {
                        setState(() => _bedTime = picked);
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 48),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveSettings,
                child: const Text('Save Settings'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final String time;
  final VoidCallback onTap;

  const _TimeTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.silverDivider, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.slateText),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
