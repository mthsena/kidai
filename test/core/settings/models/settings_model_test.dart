import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/settings/configs/settings_config.dart';
import 'package:skooland/core/settings/models/settings_hud_side_model.dart';
import 'package:skooland/core/settings/models/settings_model.dart';
import 'package:skooland/core/settings/models/settings_quality_model.dart';

void main() {
  final SettingsModel defaults = SettingsModel.defaults(startLevel: SettingsQuality.medium);

  test('toMap e fromMap preservam os valores', () {
    final SettingsModel changed = defaults.withValues(
      values: {
        SettingsConfig.cardSideKey: SettingsHudSide.right.name,
        SettingsConfig.minimapScaleKey: 1.25,
        SettingsConfig.showMinimapKey: false,
      },
    );
    final SettingsModel restored = SettingsModel.fromMap(map: changed.toMap(), fallback: defaults);
    expect(restored.toMap(), changed.toMap());
  });

  test('valores desconhecidos voltam ao padrão', () {
    final SettingsModel restored = SettingsModel.fromMap(
      map: {SettingsConfig.cardSideKey: 'top', SettingsConfig.qualityKey: 'ultra'},
      fallback: defaults,
    );
    expect(restored.cardSide, defaults.cardSide);
    expect(restored.quality, defaults.quality);
  });

  test('transparência dos controles soma com a do HUD e o vidro tem opacidade mínima', () {
    final SettingsModel changed = defaults.withValues(
      values: {
        SettingsConfig.hudTransparencyKey: 0.5,
        SettingsConfig.controlsTransparencyKey: 0.5,
        SettingsConfig.glassTransparencyKey: 1.0,
      },
    );
    expect(changed.hudOpacity, 0.5);
    expect(changed.controlsOpacity, 0.25);
    expect(changed.glassOpacity, SettingsConfig.minGlassOpacity);
  });
}
