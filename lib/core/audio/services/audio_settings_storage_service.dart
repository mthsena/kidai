import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../log/services/log_service.dart';
import '../configs/audio_config.dart';
import '../models/audio_settings_model.dart';

class AudioSettingsStorageService {
  final FlutterSecureStorage storage;
  final LogService logService;

  AudioSettingsStorageService({
    required this.storage,
    required this.logService,
  });

  Future<AudioSettingsModel> read() async {
    final String raw = await storage.read(key: AudioConfig.storageKey) ?? '';
    if (raw.isEmpty) {
      return AudioSettingsModel.defaults;
    }
    try {
      return AudioSettingsModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException catch (error) {
      logService.send('audio_settings_read_failed error=$error');
      return AudioSettingsModel.defaults;
    } on TypeError catch (error) {
      logService.send('audio_settings_read_failed error=$error');
      return AudioSettingsModel.defaults;
    }
  }

  Future<void> write({
    required AudioSettingsModel settings,
  }) async {
    await storage.write(key: AudioConfig.storageKey, value: jsonEncode(settings.toMap()));
  }
}
