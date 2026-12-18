import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_layout_config.dart';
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

  Widget _buildGrid(BuildContext context, BoxConstraints constraints) {
    final int columns = (constraints.maxWidth / SkinSelectConfig.minCardWidth).floor().clamp(
      SkinSelectConfig.minGridColumns,
      SkinSelectConfig.gridColumns,
    );
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: columns,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return ThemePanelWidget(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ThemeLayoutConfig.isCompact(context) ? ThemeSizesConfig.spaceMd : ThemeSizesConfig.spaceLg,
        children: [
          const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(SkinSelectTextsConfig.title, style: ThemeTypographyConfig.title, maxLines: 1),
          ),
          Flexible(
            child: LayoutBuilder(builder: _buildGrid),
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
              busy: busy,
              onPressed: onEnter,
            ),
          ),
        ],
      ),
    );
  }
}
