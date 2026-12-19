import 'package:material_ui/material_ui.dart';

import '../../../core/settings/configs/settings_config.dart';
import '../../../core/settings/models/settings_hud_anchor_model.dart';
import '../../../core/settings/models/settings_hud_axis_model.dart';
import '../../../core/settings/models/settings_hud_side_model.dart';
import '../../../core/settings/models/settings_model.dart';
import '../../../core/theme/widgets/theme_dropdown_widget.dart';
import '../../../core/theme/widgets/theme_setting_row_widget.dart';
import '../../../core/theme/widgets/theme_slider_widget.dart';
import '../../../core/theme/widgets/theme_switch_widget.dart';
import '../configs/settings_texts_config.dart';
import '../models/settings_actions_model.dart';

class SettingsInterfaceTabWidget extends StatelessWidget {
  final SettingsModel settings;
  final SettingsActionsModel actions;

  const SettingsInterfaceTabWidget({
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
          label: SettingsTextsConfig.controlsTransparency,
          hint: '',
          control: ThemeSliderWidget(
            value: settings.controlsTransparency,
            min: 0,
            max: 1,
            semanticLabel: SettingsTextsConfig.controlsTransparency,
            onChanged: (double value) {
              actions.onValue(SettingsConfig.controlsTransparencyKey, value);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.hudTransparency,
          hint: '',
          control: ThemeSliderWidget(
            value: settings.hudTransparency,
            min: 0,
            max: 1,
            semanticLabel: SettingsTextsConfig.hudTransparency,
            onChanged: (double value) {
              actions.onValue(SettingsConfig.hudTransparencyKey, value);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.showMinimap,
          hint: '',
          control: ThemeSwitchWidget(
            value: settings.showMinimap,
            semanticLabel: SettingsTextsConfig.showMinimap,
            onChanged: (bool value) {
              actions.onValue(SettingsConfig.showMinimapKey, value);
            },
          ),
        ),
        if (settings.showMinimap)
          ThemeSettingRowWidget(
            label: SettingsTextsConfig.minimapSize,
            hint: '',
            control: ThemeSliderWidget(
              value: settings.minimapScale,
              min: SettingsConfig.minMinimapScale,
              max: SettingsConfig.maxMinimapScale,
              semanticLabel: SettingsTextsConfig.minimapSize,
              onChanged: (double value) {
                actions.onValue(SettingsConfig.minimapScaleKey, value);
              },
            ),
          ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.showClock,
          hint: '',
          control: ThemeSwitchWidget(
            value: settings.showClock,
            semanticLabel: SettingsTextsConfig.showClock,
            onChanged: (bool value) {
              actions.onValue(SettingsConfig.showClockKey, value);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.showFps,
          hint: '',
          control: ThemeSwitchWidget(
            value: settings.showFps,
            semanticLabel: SettingsTextsConfig.showFps,
            onChanged: (bool value) {
              actions.onValue(SettingsConfig.showFpsKey, value);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.cardSide,
          hint: SettingsTextsConfig.cardSideHint,
          control: ThemeDropdownWidget<SettingsHudSide>(
            value: settings.cardSide,
            options: SettingsHudSide.values,
            labelOf: SettingsTextsConfig.sideOf,
            semanticLabel: SettingsTextsConfig.cardSide,
            onChanged: (SettingsHudSide value) {
              actions.onValue(SettingsConfig.cardSideKey, value.name);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.statusAnchor,
          hint: '',
          control: ThemeDropdownWidget<SettingsHudAnchor>(
            value: settings.statusAnchor,
            options: SettingsHudAnchor.values,
            labelOf: SettingsTextsConfig.anchorOf,
            semanticLabel: SettingsTextsConfig.statusAnchor,
            onChanged: (SettingsHudAnchor value) {
              actions.onValue(SettingsConfig.statusAnchorKey, value.name);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.statusAxis,
          hint: '',
          control: ThemeDropdownWidget<SettingsHudAxis>(
            value: settings.statusAxis,
            options: SettingsHudAxis.values,
            labelOf: SettingsTextsConfig.axisOf,
            semanticLabel: SettingsTextsConfig.statusAxis,
            onChanged: (SettingsHudAxis value) {
              actions.onValue(SettingsConfig.statusAxisKey, value.name);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.menusAnchor,
          hint: '',
          control: ThemeDropdownWidget<SettingsHudAnchor>(
            value: settings.menusAnchor,
            options: SettingsHudAnchor.values,
            labelOf: SettingsTextsConfig.anchorOf,
            semanticLabel: SettingsTextsConfig.menusAnchor,
            onChanged: (SettingsHudAnchor value) {
              actions.onValue(SettingsConfig.menusAnchorKey, value.name);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.menusAxis,
          hint: '',
          control: ThemeDropdownWidget<SettingsHudAxis>(
            value: settings.menusAxis,
            options: SettingsHudAxis.values,
            labelOf: SettingsTextsConfig.axisOf,
            semanticLabel: SettingsTextsConfig.menusAxis,
            onChanged: (SettingsHudAxis value) {
              actions.onValue(SettingsConfig.menusAxisKey, value.name);
            },
          ),
        ),
      ],
    );
  }
}
