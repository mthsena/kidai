import 'package:material_ui/material_ui.dart';

import '../../../core/audio/models/audio_settings_model.dart';
import '../../../core/theme/widgets/theme_setting_row_widget.dart';
import '../../../core/theme/widgets/theme_slider_widget.dart';
import '../configs/settings_texts_config.dart';
import '../models/settings_actions_model.dart';

class SettingsSoundTabWidget extends StatelessWidget {
  final AudioSettingsModel audio;
  final SettingsActionsModel actions;

  const SettingsSoundTabWidget({
    required this.audio,
    required this.actions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.master,
          hint: '',
          control: ThemeSliderWidget(
            value: audio.master,
            min: 0,
            max: 1,
            semanticLabel: SettingsTextsConfig.master,
            onChanged: (double value) {
              actions.onAudio(
                audio.copyWith(master: value, music: audio.music, effects: audio.effects, ambience: audio.ambience),
              );
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.music,
          hint: '',
          control: ThemeSliderWidget(
            value: audio.music,
            min: 0,
            max: 1,
            semanticLabel: SettingsTextsConfig.music,
            onChanged: (double value) {
              actions.onAudio(
                audio.copyWith(master: audio.master, music: value, effects: audio.effects, ambience: audio.ambience),
              );
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.effects,
          hint: '',
          control: ThemeSliderWidget(
            value: audio.effects,
            min: 0,
            max: 1,
            semanticLabel: SettingsTextsConfig.effects,
            onChanged: (double value) {
              actions.onAudio(
                audio.copyWith(master: audio.master, music: audio.music, effects: value, ambience: audio.ambience),
              );
            },
          ),
        ),
        ThemeSettingRowWidget(
          label: SettingsTextsConfig.ambience,
          hint: '',
          control: ThemeSliderWidget(
            value: audio.ambience,
            min: 0,
            max: 1,
            semanticLabel: SettingsTextsConfig.ambience,
            onChanged: (double value) {
              actions.onAudio(
                audio.copyWith(master: audio.master, music: audio.music, effects: audio.effects, ambience: value),
              );
            },
          ),
        ),
      ],
    );
  }
}
