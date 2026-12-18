import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_panel_widget.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../configs/skin_select_config.dart';
import '../configs/skin_select_texts_config.dart';
import 'skin_select_card_widget.dart';

class SkinSelectPanelWidget extends StatelessWidget {
  final List<CharacterSkin> skins;
  final CharacterSkin selectedSkin;
  final List<CharacterSkin> lockedSkins;
  final String message;
  final bool busy;
  final ValueChanged<CharacterSkin> onSelect;
  final VoidCallback onEnter;

  const SkinSelectPanelWidget({
    required this.skins,
    required this.selectedSkin,
    required this.lockedSkins,
    required this.message,
    required this.busy,
    required this.onSelect,
    required this.onEnter,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ThemePanelWidget(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ThemeSizesConfig.spaceLg,
        children: [
          const Text(SkinSelectTextsConfig.title, style: ThemeTypographyConfig.title, textAlign: TextAlign.center),
          Flexible(
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: SkinSelectConfig.gridColumns,
              childAspectRatio: SkinSelectConfig.cardAspectRatio,
              mainAxisSpacing: ThemeSizesConfig.spaceMd,
              crossAxisSpacing: ThemeSizesConfig.spaceMd,
              padding: const EdgeInsets.all(ThemeSizesConfig.spaceXs),
              children: [
                for (final CharacterSkin skin in skins)
                  SkinSelectCardWidget(
                    skin: skin,
                    selected: skin == selectedSkin,
                    locked: lockedSkins.contains(skin),
                    onTap: () {
                      onSelect(skin);
                    },
                  ),
              ],
            ),
          ),
          if (message.isNotEmpty) ...[
            Text(message, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ThemeSizesConfig.spaceXxl),
            child: ThemeButtonWidget(
              label: SkinSelectTextsConfig.enter,
              variant: ThemeButtonVariant.primary,
              enabled: !busy,
              onPressed: onEnter,
            ),
          ),
        ],
      ),
    );
  }
}
