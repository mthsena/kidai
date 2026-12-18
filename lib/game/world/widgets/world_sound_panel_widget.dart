import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_glass_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';

class WorldSoundPanelWidget extends StatelessWidget {
  final double music;
  final double effects;
  final ValueChanged<double> onMusicChanged;
  final ValueChanged<double> onEffectsChanged;
  final VoidCallback onClose;

  const WorldSoundPanelWidget({
    required this.music,
    required this.effects,
    required this.onMusicChanged,
    required this.onEffectsChanged,
    required this.onClose,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: WorldTextsConfig.closeSound,
            button: true,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onClose),
          ),
        ),
        Center(
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: WorldHudConfig.dialogMaxWidth),
                child: ThemeGlassWidget(
                  borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusXl),
                  child: Padding(
                    padding: const EdgeInsets.all(ThemeSizesConfig.spaceLg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: ThemeSizesConfig.spaceSm,
                      children: [
                        Row(
                          children: [
                            const Expanded(child: Text(WorldTextsConfig.sound, style: ThemeTypographyConfig.subtitle)),
                            ThemeIconButtonWidget(
                              icon: ThemeIconsConfig.x,
                              semanticLabel: WorldTextsConfig.closeSound,
                              variant: ThemeButtonVariant.neutral,
                              onPressed: onClose,
                            ),
                          ],
                        ),
                        _line(label: WorldTextsConfig.soundMusic, value: music, onChanged: onMusicChanged),
                        _line(label: WorldTextsConfig.soundEffects, value: effects, onChanged: onEffectsChanged),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _line({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      spacing: ThemeSizesConfig.spaceSm,
      children: [
        SizedBox(
          width: WorldHudConfig.soundLabelWidth,
          child: Text(label, style: ThemeTypographyConfig.label),
        ),
        Expanded(
          child: Slider(
            value: value,
            onChanged: onChanged,
            activeColor: ThemeColorsConfig.secondary,
            inactiveColor: ThemeColorsConfig.disabled,
            thumbColor: ThemeColorsConfig.secondary,
            semanticFormatterCallback: _semanticValue,
            label: label,
          ),
        ),
        SizedBox(
          width: WorldHudConfig.soundValueWidth,
          child: Text(
            WorldTextsConfig.percent(value: value),
            style: ThemeTypographyConfig.label,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  String _semanticValue(double value) {
    return WorldTextsConfig.percent(value: value);
  }
}
