import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/providers/repositories.dart';
import 'package:water_tracker/core/theme/app_theme.dart';

class QuickAddSection extends ConsumerStatefulWidget {
  final Function(int amount, String label, String icon) onAdd;

  const QuickAddSection({super.key, required this.onAdd});

  @override
  ConsumerState<QuickAddSection> createState() => _QuickAddSectionState();
}

class _QuickAddSectionState extends ConsumerState<QuickAddSection> {
  late int _selectedAmount;
  late List<Map<String, dynamic>> _options;

  static const _icons = [
    Icons.local_drink_rounded,
    Icons.water_drop_rounded,
    Icons.opacity_rounded,
  ];
  static const _iconKeys = ['glass', 'drop', 'bottle'];

  @override
  void initState() {
    super.initState();
    _loadPresets();
  }

  void _loadPresets() {
    final presets = ref.read(presetsRepositoryProvider).getCustomPresets();
    _options = List.generate(
      3,
      (i) => {
        'amount': presets[i],
        'label': '${presets[i]}ml',
        'iconData': _icons[i],
        'icon': _iconKeys[i],
      },
    );
    _selectedAmount = presets[0];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'QUICK ADD',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.slateText,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _options.map((option) {
            final int amount = option['amount'];
            final IconData iconData = option['iconData'];
            final bool isActive = amount == _selectedAmount;

            return Expanded(
              child: Semantics(
                label: 'Select ${amount}ml preset',
                button: true,
                selected: isActive,
                child: GestureDetector(
                  onTap: () {
                    setState(() => _selectedAmount = amount);
                  },
                  child: Container(
                  margin: EdgeInsets.only(
                    right: option == _options.last ? 0 : 12,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.oceanSkyBlue
                        : Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppColors.oceanSkyBlue.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive
                              ? Colors.white.withValues(alpha: 0.2)
                              : AppColors.softMistBlue,
                        ),
                        child: Icon(
                          iconData,
                          color: isActive
                              ? Colors.white
                              : AppColors.oceanSkyBlue,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${amount}ml',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isActive
                              ? Colors.white
                              : AppColors.charcoalInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          }).toList(),
        ),
        const SizedBox(height: 24),

        // Primary Confirm Button
        ElevatedButton(
          onPressed: () {
            final option = _options.firstWhere(
              (o) => o['amount'] == _selectedAmount,
            );
            widget.onAdd(option['amount'], option['label'], option['icon']);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.oceanSkyBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(56),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 4,
            shadowColor: AppColors.oceanSkyBlue.withValues(alpha: 0.4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline_rounded, size: 20),
              const SizedBox(width: 8),
              Text(
                'Confirm ${_selectedAmount}ml',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Secondary Custom Amount Button
        OutlinedButton(
          onPressed: () => _showCustomAddDialog(context),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: BorderSide(
              color: AppColors.oceanSkyBlue.withValues(alpha: 0.5),
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, color: AppColors.oceanSkyBlue, size: 20),
              SizedBox(width: 8),
              Text(
                'Add Custom Amount',
                style: TextStyle(
                  color: AppColors.oceanSkyBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showCustomAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        int amount = -1; // -1 = no valid input yet
        String? errorText;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text('Custom Amount'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    decoration: InputDecoration(
                      suffixText: 'ml',
                      hintText: '50 – 2000',
                      border: const OutlineInputBorder(),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppColors.oceanSkyBlue,
                          width: 2,
                        ),
                      ),
                      errorText: errorText,
                    ),
                    onChanged: (val) {
                      final parsed = int.tryParse(val);
                      setState(() {
                        if (val.isEmpty) {
                          errorText = null;
                          amount = -1;
                        } else if (parsed == null ||
                            parsed < 50 ||
                            parsed > 2000) {
                          errorText = 'Enter a value between 50 and 2000 ml';
                          amount = -1;
                        } else {
                          errorText = null;
                          amount = parsed;
                        }
                      });
                    },
                  ),
                ],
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.oceanSkyBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: amount > 0
                      ? () {
                          Navigator.pop(context);
                          widget.onAdd(amount, 'Custom', 'custom');
                        }
                      : null,
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
