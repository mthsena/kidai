import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/log/services/log_service.dart';
import 'package:skooland/core/settings/configs/settings_config.dart';
import 'package:skooland/core/settings/models/settings_fps_limit_model.dart';
import 'package:skooland/core/settings/models/settings_quality_model.dart';
import 'package:skooland/core/settings/models/settings_resolution_model.dart';
import 'package:skooland/core/settings/models/settings_shadow_model.dart';
import 'package:skooland/core/settings/services/settings_service.dart';
import 'package:skooland/core/settings/services/settings_storage_service.dart';

SettingsService _service({
  required bool isMobile,
}) {
  return SettingsService(
    storageService: SettingsStorageService(storage: const FlutterSecureStorage(), logService: LogService()),
    logService: LogService(),
    isMobile: isMobile,
  );
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('celular começa no automático em média e computador em máxima', () async {
    final SettingsService mobile = _service(isMobile: true);
    await mobile.load();
    expect(mobile.settings.value.quality, SettingsQuality.automatic);
    expect(mobile.settings.value.autoLevel, SettingsQuality.medium);
    expect(mobile.settings.value.resolution, SettingsResolution.p720);
    final SettingsService desktop = _service(isMobile: false);
    await desktop.load();
    expect(desktop.settings.value.autoLevel, SettingsQuality.maximum);
    expect(desktop.settings.value.shadow, SettingsShadow.soft);
  });

  test('o automático desce um nível por vez e para na baixa', () async {
    final SettingsService service = _service(isMobile: true);
    await service.load();
    expect(service.stepDownAutomatic(), isTrue);
    expect(service.settings.value.autoLevel, SettingsQuality.low);
    expect(service.settings.value.shadow, SettingsShadow.off);
    expect(service.settings.value.fpsLimit, SettingsFpsLimit.fps30);
    expect(service.settings.value.glassBlur, isFalse);
    expect(service.stepDownAutomatic(), isFalse);
  });

  test('preset fixo não desce e mudar uma opção vira personalizado', () async {
    final SettingsService service = _service(isMobile: true);
    await service.load();
    service.chooseQuality(quality: SettingsQuality.high);
    expect(service.settings.value.resolution, SettingsResolution.p900);
    expect(service.stepDownAutomatic(), isFalse);
    service.setShadow(shadow: SettingsShadow.soft);
    expect(service.settings.value.quality, SettingsQuality.custom);
    expect(service.settings.value.resolution, SettingsResolution.p900);
    service.chooseQuality(quality: SettingsQuality.automatic);
    expect(service.settings.value.autoLevel, SettingsQuality.medium);
    expect(service.settings.value.shadow, SettingsShadow.simple);
  });

  test('salva, recarrega e restaura o padrão', () async {
    final SettingsService service = _service(isMobile: true);
    await service.load();
    service.setValue(key: SettingsConfig.hudTransparencyKey, value: 0.3);
    service.setValue(key: SettingsConfig.showFpsKey, value: true);
    await Future<void>.delayed(Duration.zero);
    final SettingsService reloaded = _service(isMobile: true);
    await reloaded.load();
    expect(reloaded.settings.value.hudTransparency, 0.3);
    expect(reloaded.settings.value.showFps, isTrue);
    reloaded.reset();
    expect(reloaded.settings.value.hudTransparency, 0);
    expect(reloaded.settings.value.showFps, isFalse);
  });
}
