import 'package:flutter/material.dart';

import '../models/shop_settings.dart';
import '../repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._repository);
  final SettingsRepository _repository;

  ShopSettings shopSettings = const ShopSettings();
  bool loading = true;

  ThemeMode get themeMode => switch (shopSettings.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  Future<void> load() async {
    loading = true;
    notifyListeners();
    shopSettings = await _repository.load();
    loading = false;
    notifyListeners();
  }

  Future<void> save(ShopSettings settings) async {
    shopSettings = settings;
    notifyListeners();
    await _repository.save(settings);
  }
}
