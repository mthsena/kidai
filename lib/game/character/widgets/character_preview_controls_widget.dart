import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../configs/character_texts_config.dart';
import '../models/character_animation_model.dart';
import '../models/character_skin_model.dart';

class CharacterPreviewControlsWidget extends StatelessWidget {
  final CharacterSkin selectedSkin;
  final bool hasAnimations;
  final ValueChanged<CharacterSkin> onSelect;
  final ValueChanged<CharacterAnimation> onPlay;
  final VoidCallback onBack;

  const CharacterPreviewControlsWidget({
    required this.selectedSkin,
    required this.hasAnimations,
    required this.onSelect,
    required this.onPlay,
    required this.onBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: ThemeIconButtonWidget(
                icon: Icons.arrow_back_rounded,
                semanticLabel: CharacterTextsConfig.back,
                variant: ThemeButtonVariant.neutral,
                onPressed: onBack,
              ),
            ),
            if (hasAnimations)
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  direction: Axis.vertical,
                  spacing: ThemeSizesConfig.spaceMd,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    for (final CharacterAnimation animation in CharacterAnimation.values)
                      ThemeButtonWidget(
                        label: animation.label,
                        icon: Icons.play_arrow_rounded,
                        variant: ThemeButtonVariant.neutral,
                        enabled: true,
                        onPressed: () {
                          onPlay(animation);
                        },
                      ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Wrap(
                spacing: ThemeSizesConfig.spaceMd,
                runSpacing: ThemeSizesConfig.spaceMd,
                alignment: WrapAlignment.center,
                children: [
                  for (final CharacterSkin skin in CharacterSkin.values)
                    ThemeButtonWidget(
                      label: skin.label,
                      icon: Icons.face_rounded,
                      variant: skin == selectedSkin ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
                      enabled: true,
                      onPressed: () {
                        onSelect(skin);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
