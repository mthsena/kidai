import 'package:material_ui/material_ui.dart';

import '../../../core/audio/models/audio_settings_model.dart';
import '../../../core/settings/models/settings_model.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_window_widget.dart';
import '../configs/settings_texts_config.dart';
import '../models/settings_actions_model.dart';
import '../models/settings_tab_model.dart';
import 'settings_effects_tab_widget.dart';
import 'settings_interface_tab_widget.dart';
import 'settings_sound_tab_widget.dart';
import 'settings_test_tab_widget.dart';
import 'settings_video_tab_widget.dart';

class SettingsPanelWidget extends StatefulWidget {
  final SettingsModel settings;
  final AudioSettingsModel audio;
  final int crowd;
  final List<int> crowdOptions;
  final bool showTest;
  final SettingsActionsModel actions;

  const SettingsPanelWidget({
    required this.settings,
    required this.audio,
    required this.crowd,
    required this.crowdOptions,
    required this.showTest,
    required this.actions,
    super.key,
  });

  @override
  State<SettingsPanelWidget> createState() {
    return _SettingsPanelWidgetState();
  }
}

class _SettingsPanelWidgetState extends State<SettingsPanelWidget> {
  SettingsTab _tab = SettingsTab.video;

  List<SettingsTab> get _tabs {
    return [
      for (final SettingsTab tab in SettingsTab.values)
        if (tab != SettingsTab.test || widget.showTest) tab,
    ];
  }

  void _show(SettingsTab tab) {
    setState(() {
      _tab = tab;
    });
  }

  Widget _content() {
    switch (_tab) {
      case SettingsTab.video:
        return SettingsVideoTabWidget(settings: widget.settings, actions: widget.actions);
      case SettingsTab.effects:
        return SettingsEffectsTabWidget(settings: widget.settings, actions: widget.actions);
      case SettingsTab.sound:
        return SettingsSoundTabWidget(audio: widget.audio, actions: widget.actions);
      case SettingsTab.interface:
        return SettingsInterfaceTabWidget(settings: widget.settings, actions: widget.actions);
      case SettingsTab.test:
        return SettingsTestTabWidget(
          settings: widget.settings,
          crowd: widget.crowd,
          crowdOptions: widget.crowdOptions,
          actions: widget.actions,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ThemeWindowWidget(
      title: SettingsTextsConfig.title,
      closeLabel: SettingsTextsConfig.close,
      onClose: widget.actions.onClose,
      tabs: [
        for (final SettingsTab tab in _tabs)
          ThemeButtonWidget(
            label: SettingsTextsConfig.tab(tab),
            variant: tab == _tab ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
            enabled: true,
            busy: false,
            onPressed: () {
              _show(tab);
            },
          ),
      ],
      bodyHeight: ThemeSizesConfig.windowBodyHeight,
      body: SingleChildScrollView(
        key: ValueKey<SettingsTab>(_tab),
        child: _content(),
      ),
      actions: [
        ThemeButtonWidget(
          label: SettingsTextsConfig.reset,
          variant: ThemeButtonVariant.neutral,
          enabled: true,
          busy: false,
          onPressed: widget.actions.onReset,
        ),
        ThemeButtonWidget(
          label: SettingsTextsConfig.close,
          variant: ThemeButtonVariant.primary,
          enabled: true,
          busy: false,
          onPressed: widget.actions.onClose,
        ),
      ],
    );
  }
}
