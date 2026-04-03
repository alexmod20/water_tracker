import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_tracker/core/providers/repositories.dart';
import 'package:water_tracker/features/settings/domain/repositories/theme_repository.dart';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  late ThemeRepository _themeRepo;

  @override
  ThemeMode build() {
    _themeRepo = ref.read(themeRepositoryProvider);
    return _parseMode(_themeRepo.getThemeMode());
  }

  ThemeMode _parseMode(String key) {
    switch (key) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final key = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.dark
            ? 'dark'
            : 'system';
    await _themeRepo.setThemeMode(key);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
