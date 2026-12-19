import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../log/services/log_service.dart';
import '../configs/settings_config.dart';
import '../models/settings_model.dart';

class SettingsStorageService {
  final FlutterSecureStorage storage;
  final LogService logService;

  SettingsStorageService({
    required this.storage,
    required this.logService,
  });

  Future<SettingsModel> read({
    required SettingsModel fallback,
  }) async {
    final String raw = await storage.read(key: SettingsConfig.storageKey) ?? '';
    if (raw.isEmpty) {
      return fallback;
    }
    try {
      return SettingsModel.fromMap(map: jsonDecode(raw) as Map<String, dynamic>, fallback: fallback);
    } on FormatException catch (error) {
      logService.send('settings_read_failed error=$error');
      return fallback;
    } on TypeError catch (error) {
      logService.send('settings_read_failed error=$error');
      return fallback;
    }
  }

  Future<void> write({
    required SettingsModel settings,
  }) async {
    await storage.write(key: SettingsConfig.storageKey, value: jsonEncode(settings.toMap()));
  }
}
