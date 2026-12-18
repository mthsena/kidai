import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../../../core/theme/widgets/theme_panel_widget.dart';
import '../../../game/character/configs/character_texts_config.dart';
import '../../../game/character/models/character_animation_model.dart';
import '../../../game/character/models/character_sex_model.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../configs/animation_review_config.dart';
import '../configs/animation_review_texts_config.dart';

class AnimationReviewPanelWidget extends StatelessWidget {
  final CharacterSkin skin;
  final int skinIndex;
  final int skinCount;
  final CharacterAnimation animation;
  final bool paused;
  final double speed;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<CharacterAnimation> onAnimation;
  final VoidCallback onTogglePause;
  final VoidCallback onReplay;
  final ValueChanged<double> onSpeed;

  const AnimationReviewPanelWidget({
    required this.skin,
    required this.skinIndex,
    required this.skinCount,
    required this.animation,
    required this.paused,
    required this.speed,
    required this.onPrevious,
    required this.onNext,
    required this.onAnimation,
    required this.onTogglePause,
    required this.onReplay,
    required this.onSpeed,
    super.key,
  });

  String _sexLabel() {
    switch (skin.sex) {
      case CharacterSex.boy:
        return CharacterTextsConfig.boy;
      case CharacterSex.girl:
        return CharacterTextsConfig.girl;
    }
  }

  String _speedLabel(double value) {
    final String number = value == value.truncateToDouble()
        ? value.toInt().toString()
        : value.toString().replaceAll('.', ',');
    return '$number${AnimationReviewTextsConfig.speedSuffix}';
  }

  @override
  Widget build(BuildContext context) {
    return ThemePanelWidget(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ThemeSizesConfig.spaceMd,
          children: [
            const Text(
              AnimationReviewTextsConfig.title,
              style: ThemeTypographyConfig.title,
              textAlign: TextAlign.center,
            ),
            Row(
              spacing: ThemeSizesConfig.spaceSm,
              children: [
                ThemeIconButtonWidget(
                  icon: ThemeIconsConfig.chevronLeft,
                  semanticLabel: AnimationReviewTextsConfig.previous,
                  variant: ThemeButtonVariant.neutral,
                  onPressed: onPrevious,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${_sexLabel()} ${skin.number} · ${skin.label}',
                        style: ThemeTypographyConfig.subtitle,
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        '${skin.skinId} · ${skinIndex + 1}/$skinCount',
                        style: ThemeTypographyConfig.caption,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                ThemeIconButtonWidget(
                  icon: ThemeIconsConfig.chevronRight,
                  semanticLabel: AnimationReviewTextsConfig.next,
                  variant: ThemeButtonVariant.neutral,
                  onPressed: onNext,
                ),
              ],
            ),
            const Text(AnimationReviewTextsConfig.animations, style: ThemeTypographyConfig.label),
            for (int row = 0; row < CharacterAnimation.values.length; row += AnimationReviewConfig.animationColumns)
              Row(
                spacing: ThemeSizesConfig.spaceSm,
                children: [
                  for (final CharacterAnimation item
                      in CharacterAnimation.values.skip(row).take(AnimationReviewConfig.animationColumns))
                    Expanded(
                      child: ThemeButtonWidget(
                        label: item.label,
                        variant: item == animation ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
                        enabled: true,
                        busy: false,
                        onPressed: () {
                          onAnimation(item);
                        },
                      ),
                    ),
                ],
              ),
            const Text(AnimationReviewTextsConfig.playback, style: ThemeTypographyConfig.label),
            Row(
              spacing: ThemeSizesConfig.spaceSm,
              children: [
                ThemeIconButtonWidget(
                  icon: paused ? ThemeIconsConfig.play : ThemeIconsConfig.pause,
                  semanticLabel: paused ? AnimationReviewTextsConfig.resume : AnimationReviewTextsConfig.pause,
                  variant: paused ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
                  onPressed: onTogglePause,
                ),
                ThemeIconButtonWidget(
                  icon: ThemeIconsConfig.rotateCcw,
                  semanticLabel: AnimationReviewTextsConfig.replay,
                  variant: ThemeButtonVariant.neutral,
                  onPressed: onReplay,
                ),
                for (final double value in AnimationReviewConfig.speeds)
                  Expanded(
                    child: Semantics(
                      label: AnimationReviewTextsConfig.speed,
                      selected: value == speed,
                      child: ThemeButtonWidget(
                        label: _speedLabel(value),
                        variant: value == speed ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
                        enabled: true,
                        busy: false,
                        onPressed: () {
                          onSpeed(value);
                        },
                      ),
                    ),
                  ),
              ],
            ),
            const Text(
              AnimationReviewTextsConfig.hint,
              style: ThemeTypographyConfig.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
