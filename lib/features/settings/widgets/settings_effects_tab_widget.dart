import 'package:material_ui/material_ui.dart';

import '../../../core/settings/configs/settings_config.dart';
import '../../../core/settings/models/settings_model.dart';
import '../../../core/settings/models/settings_shadow_model.dart';
import '../../../core/theme/widgets/theme_dropdown_widget.dart';
import '../../../core/theme/widgets/theme_setting_row_widget.dart';
import '../../../core/theme/widgets/theme_slider_widget.dart';
import '../../../core/theme/widgets/theme_switch_widget.dart';
import '../configs/settings_texts_config.dart';
import '../models/settings_actions_model.dart';

class SettingsEffectsTabWidget extends StatelessWidget {
  final SettingsModel settings;
  final SettingsActionsModel actions;

  const SettingsEffectsTabWidget({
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
          label: SettingsTextsConfig.shadows,
          hint: '',
          control: ThemeDropdownWidget<SettingsShadow>(
            value: settings.shadow,
            options: SettingsShadow.values,
            labelOf: SettingsTextsConfig.shadowOf,
            semanticLabel: SettingsTextsConfig.shadows,
            onChanged: actions.onShadow,
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.outlines,
          hint: '',
          control: ThemeSwitchWidget(
            value: settings.outlines,
            semanticLabel: SettingsTextsConfig.outlines,
            onChanged: (bool value) {
              actions.onValue(SettingsConfig.outlinesKey, value);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.fog,
          hint: '',
          control: ThemeSwitchWidget(
            value: settings.fog,
            semanticLabel: SettingsTextsConfig.fog,
            onChanged: (bool value) {
              actions.onValue(SettingsConfig.fogKey, value);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.glassBlur,
          hint: '',
          control: ThemeSwitchWidget(
            value: settings.glassBlur,
            semanticLabel: SettingsTextsConfig.glassBlur,
            onChanged: actions.onGlassBlur,
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.glassTransparency,
          hint: '',
          control: ThemeSliderWidget(
            value: settings.glassTransparency,
            min: 0,
            max: 1,
            semanticLabel: SettingsTextsConfig.glassTransparency,
            onChanged: (double value) {
              actions.onValue(SettingsConfig.glassTransparencyKey, value);
            },
          ),
        ),
      ],
    );
  }
}
