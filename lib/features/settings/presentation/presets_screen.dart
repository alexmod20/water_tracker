import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/providers/repositories.dart';
import 'package:water_tracker/core/theme/app_theme.dart';

class PresetsScreen extends ConsumerStatefulWidget {
  const PresetsScreen({super.key});

  @override
  ConsumerState<PresetsScreen> createState() => _PresetsScreenState();
}

class _PresetsScreenState extends ConsumerState<PresetsScreen> {
  late List<TextEditingController> _controllers;
  late List<String?> _errors;

  @override
  void initState() {
    super.initState();
    final presets = ref.read(presetsRepositoryProvider).getCustomPresets();
    _controllers = presets.map((p) => TextEditingController(text: '$p')).toList();
    _errors = List.filled(3, null);
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool _validate() {
    bool isValid = true;
    for (int i = 0; i < 3; i++) {
      final text = _controllers[i].text;
      final parsed = int.tryParse(text);
      String? error;
      if (text.isEmpty || parsed == null) {
        error = 'Required';
        isValid = false;
      } else if (parsed < 50 || parsed > 2000) {
        error = '50–2000 ml';
        isValid = false;
      }
      _errors[i] = error;
    }
    setState(() {});
    return isValid;
  }

  Future<void> _save() async {
    if (!_validate()) return;
    final presets = _controllers.map((c) => int.parse(c.text)).toList();
    await ref.read(presetsRepositoryProvider).saveCustomPresets(presets);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Quick-add presets saved!'),
          backgroundColor: AppColors.freshMintGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Small', 'Medium', 'Large'];
    const icons = [
      Icons.local_drink_rounded,
      Icons.water_drop_rounded,
      Icons.opacity_rounded,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick-Add Presets'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customize your three preset water amounts. Each must be between 50 and 2000 ml.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            ...List.generate(3, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.softMistBlue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icons[i], color: AppColors.oceanSkyBlue),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: _controllers[i],
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(
                          labelText: labels[i],
                          suffixText: 'ml',
                          hintText: '50–2000',
                          errorText: _errors[i],
                        ),
                        onChanged: (_) => _validate(),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save Presets'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
