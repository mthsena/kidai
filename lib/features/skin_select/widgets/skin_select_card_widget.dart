import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/widgets/theme_glossy_widget.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../configs/skin_select_config.dart';
import '../configs/skin_select_texts_config.dart';

class SkinSelectCardWidget extends StatelessWidget {
  final CharacterSkin skin;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  const SkinSelectCardWidget({
    required this.skin,
    required this.selected,
    required this.locked,
    required this.onTap,
    super.key,
  });

  String _semanticLabel() {
    final List<String> parts = [
      skin.label,
      if (locked) ...[SkinSelectTextsConfig.locked],
      if (selected) ...[SkinSelectTextsConfig.selected],
    ];
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    const BorderRadius radius = BorderRadius.all(Radius.circular(SkinSelectConfig.cardRadius));
    return Semantics(
      button: true,
      selected: selected,
      label: _semanticLabel(),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          spacing: ThemeSizesConfig.spaceXs,
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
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
                          child: Image.asset(skin.facePath, fit: BoxFit.cover),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          border: Border.all(
                            color: selected ? ThemeColorsConfig.secondary : ThemeColorsConfig.glassBorder,
                            width: selected ? SkinSelectConfig.selectedBorderWidth : ThemeSizesConfig.borderWidth,
                          ),
                        ),
                      ),
                      if (locked) ...[
                        const Positioned(
                          right: SkinSelectConfig.badgeInset,
                          top: SkinSelectConfig.badgeInset,
                          child: SizedBox.square(
                            dimension: SkinSelectConfig.badgeSize,
                            child: ThemeGlossyWidget(
                              color: ThemeColorsConfig.primary,
                              radius: SkinSelectConfig.badgeSize,
                              depth: ThemeSizesConfig.spaceXs / 2,
                              pressed: false,
                              hovered: false,
                              child: Center(
                                child: Icon(
                                  ThemeIconsConfig.lock,
                                  size: SkinSelectConfig.badgeIconSize,
                                  color: ThemeColorsConfig.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (selected) ...[
                        const Positioned(
                          right: SkinSelectConfig.badgeInset,
                          bottom: SkinSelectConfig.badgeInset,
                          child: SizedBox.square(
                            dimension: SkinSelectConfig.badgeSize,
                            child: ThemeGlossyWidget(
                              color: ThemeColorsConfig.grass,
                              radius: SkinSelectConfig.badgeSize,
                              depth: ThemeSizesConfig.spaceXs / 2,
                              pressed: false,
                              hovered: false,
                              child: Center(
                                child: Icon(
                                  ThemeIconsConfig.check,
                                  size: SkinSelectConfig.badgeIconSize,
                                  color: ThemeColorsConfig.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Text(
              skin.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ThemeTypographyConfig.caption.copyWith(
                color: selected ? ThemeColorsConfig.secondary : ThemeColorsConfig.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
