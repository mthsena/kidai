import 'package:material_ui/material_ui.dart';

import '../../../core/settings/configs/settings_config.dart';
import '../../../core/settings/models/settings_model.dart';
import '../../../core/theme/widgets/theme_dropdown_widget.dart';
import '../../../core/theme/widgets/theme_setting_row_widget.dart';
import '../../../core/theme/widgets/theme_switch_widget.dart';
import '../configs/settings_texts_config.dart';
import '../models/settings_actions_model.dart';

class SettingsTestTabWidget extends StatelessWidget {
  final SettingsModel settings;
  final int crowd;
  final List<int> crowdOptions;
  final SettingsActionsModel actions;

  const SettingsTestTabWidget({
    required this.settings,
    required this.crowd,
    required this.crowdOptions,
    required this.actions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.showPerformance,
          hint: '',
          control: ThemeSwitchWidget(
            value: settings.showPerformance,
            semanticLabel: SettingsTextsConfig.showPerformance,
            onChanged: (bool value) {
              actions.onValue(SettingsConfig.showPerformanceKey, value);
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.crowd,
          hint: '',
          control: ThemeDropdownWidget<int>(
            value: crowd,
            options: crowdOptions,
            labelOf: SettingsTextsConfig.crowdOf,
            semanticLabel: SettingsTextsConfig.crowd,
            onChanged: actions.onCrowd,
          ),
        ),
      ],
    );
  }
}
