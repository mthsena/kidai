import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/widgets/theme_glass_scope_widget.dart';
import '../../character/models/character_skin_model.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_texts_config.dart';
import '../models/world_level_model.dart';

class WorldPlayerCardWidget extends StatelessWidget {
  final CharacterSkin skin;
  final String nickname;
  final WorldLevel level;
  final int experience;
  final double progress;

  const WorldPlayerCardWidget({
    required this.skin,
    required this.nickname,
    required this.level,
    required this.experience,
    required this.progress,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const BorderRadius radius = BorderRadius.all(Radius.circular(ThemeSizesConfig.radiusLg));
    const BorderRadius barRadius = BorderRadius.all(Radius.circular(WorldHudConfig.xpBarHeight));
    final String levelText = '${WorldTextsConfig.levelPrefix} ${level.number} · ${level.label}';
    return Semantics(
      label: '$nickname. $levelText. $experience ${WorldTextsConfig.experience}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: ThemeColorsConfig.shadow,
              blurRadius: ThemeSizesConfig.shadowBlur,
              offset: Offset(0, ThemeSizesConfig.shadowOffset),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            enabled: ThemeGlassScopeWidget.blurredOf(context),
            filter: ImageFilter.blur(sigmaX: ThemeSizesConfig.glassBlur, sigmaY: ThemeSizesConfig.glassBlur),
            child: Container(
              width: WorldHudConfig.cardWidth,
              padding: const EdgeInsets.all(ThemeSizesConfig.spaceMd),
              decoration: BoxDecoration(
                color: ThemeGlassScopeWidget.glassOf(context),
                borderRadius: radius,
                border: Border.all(color: ThemeColorsConfig.glassBorder, width: ThemeSizesConfig.panelRim),
              ),
              child: Row(
                spacing: ThemeSizesConfig.spaceMd,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: level.color, width: ThemeSizesConfig.borderWidth),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        skin.facePath,
                        width: WorldHudConfig.cardFaceSize,
                        height: WorldHudConfig.cardFaceSize,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: ThemeSizesConfig.spaceXs,
                      children: [
                        Text(
                          nickname,
                          style: ThemeTypographyConfig.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          spacing: ThemeSizesConfig.spaceXs,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(color: level.color, shape: BoxShape.circle),
                              child: const SizedBox.square(dimension: WorldHudConfig.levelDotSize),
                            ),
                            Flexible(
                              child: Text(
                                levelText,
                                style: ThemeTypographyConfig.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        ClipRRect(
                          borderRadius: barRadius,
                          child: SizedBox(
                            height: WorldHudConfig.xpBarHeight,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                const ColoredBox(color: ThemeColorsConfig.highlight),
                                FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: progress.clamp(0, 1).toDouble(),
                                  child: const DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: ThemeColorsConfig.primary,
                                      borderRadius: barRadius,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Text(
                                    '$experience ${WorldTextsConfig.experience}',
                                    style: ThemeTypographyConfig.caption,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
