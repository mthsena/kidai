import 'package:material_ui/material_ui.dart';

import '../../../core/settings/configs/settings_config.dart';
import '../../../core/settings/models/settings_fps_limit_model.dart';
import '../../../core/settings/models/settings_model.dart';
import '../../../core/settings/models/settings_quality_model.dart';
import '../../../core/settings/models/settings_resolution_model.dart';
import '../../../core/theme/widgets/theme_dropdown_widget.dart';
import '../../../core/theme/widgets/theme_setting_row_widget.dart';
import '../../../core/theme/widgets/theme_slider_widget.dart';
import '../configs/settings_texts_config.dart';
import '../models/settings_actions_model.dart';

class SettingsVideoTabWidget extends StatelessWidget {
  final SettingsModel settings;
  final SettingsActionsModel actions;

  const SettingsVideoTabWidget({
    required this.settings,
    required this.actions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.quality,
          hint: settings.quality == SettingsQuality.automatic
              ? SettingsTextsConfig.automaticHint(settings.autoLevel)
              : SettingsTextsConfig.qualityHint,
          control: ThemeDropdownWidget<SettingsQuality>(
            value: settings.quality,
            options: SettingsQuality.values,
            labelOf: SettingsTextsConfig.qualityOf,
            semanticLabel: SettingsTextsConfig.quality,
            onChanged: actions.onQuality,
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.resolution,
          hint: SettingsTextsConfig.resolutionHint,
          control: ThemeDropdownWidget<SettingsResolution>(
            value: settings.resolution,
            options: SettingsResolution.values,
            labelOf: SettingsTextsConfig.resolutionOf,
            semanticLabel: SettingsTextsConfig.resolution,
            onChanged: actions.onResolution,
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.fpsLimit,
          hint: '',
          control: ThemeDropdownWidget<SettingsFpsLimit>(
            value: settings.fpsLimit,
            options: SettingsFpsLimit.values,
            labelOf: SettingsTextsConfig.fpsLimitOf,
            semanticLabel: SettingsTextsConfig.fpsLimit,
            onChanged: actions.onFpsLimit,
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.brightness,
          hint: '',
          control: ThemeSliderWidget(
            value: settings.brightness,
            min: SettingsConfig.minBrightness,
            max: SettingsConfig.maxBrightness,
            semanticLabel: SettingsTextsConfig.brightness,
            onChanged: (double value) {
              actions.onValue(SettingsConfig.brightnessKey, value);
            },
          ),
        ),
      ],
    );
  }
}
