import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_window_widget.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../configs/skin_select_config.dart';
import '../configs/skin_select_texts_config.dart';
import 'skin_select_card_widget.dart';

class SkinSelectListWidget extends StatefulWidget {
  final List<CharacterSkin> skins;
  final CharacterSkin selectedSkin;
  final List<CharacterSkin> lockedSkins;
  final ValueChanged<CharacterSkin> onChoose;
  final VoidCallback onClose;

  const SkinSelectListWidget({
    required this.skins,
    required this.selectedSkin,
    required this.lockedSkins,
    required this.onChoose,
    required this.onClose,
    super.key,
  });

  @override
  State<SkinSelectListWidget> createState() {
    return _SkinSelectListWidgetState();
  }
}

class _SkinSelectListWidgetState extends State<SkinSelectListWidget> {
  late bool _vipTab = widget.selectedSkin.vip;
  late CharacterSkin _pending = widget.selectedSkin;

  List<CharacterSkin> get _tabSkins {
    return widget.skins.where((CharacterSkin skin) {
      return skin.vip == _vipTab;
    }).toList();
  }

  void _showTab({
    required bool vip,
  }) {
    setState(() {
      _vipTab = vip;
    });
  }

  void _mark(CharacterSkin skin) {
    setState(() {
      _pending = skin;
    });
  }

  void _choose() {
    widget.onChoose(_pending);
  }

  Widget _buildList() {
    final List<CharacterSkin> skins = _tabSkins;
    if (skins.isEmpty) {
      return const Center(
        child: Text(SkinSelectTextsConfig.empty, style: ThemeTypographyConfig.body, textAlign: TextAlign.center),
      );
    }
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(ThemeSizesConfig.spaceXs),
      itemCount: skins.length,
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(width: ThemeSizesConfig.spaceMd);
      },
      itemBuilder: (BuildContext context, int index) {
        final CharacterSkin skin = skins[index];
        return SizedBox(
          width: SkinSelectConfig.listCardWidth,
          child: SkinSelectCardWidget(
            skin: skin,
            selected: skin == _pending,
            locked: widget.lockedSkins.contains(skin),
            onTap: () {
              _mark(skin);
            },
          ),
        );
      },
    );
  }

  Widget _tab({
    required String label,
    required bool vip,
  }) {
    return ThemeButtonWidget(
      label: label,
      variant: _vipTab == vip ? ThemeButtonVariant.secondary : ThemeButtonVariant.neutral,
      enabled: true,
      busy: false,
      onPressed: () {
        _showTab(vip: vip);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ThemeWindowWidget(
      title: SkinSelectTextsConfig.list,
      closeLabel: SkinSelectTextsConfig.closeList,
      onClose: widget.onClose,
      tabs: [
        _tab(label: SkinSelectTextsConfig.free, vip: false),
        _tab(label: SkinSelectTextsConfig.vipTab, vip: true),
      ],
      bodyHeight: SkinSelectConfig.listHeight,
      body: _buildList(),
      actions: [
        ThemeButtonWidget(
          label: SkinSelectTextsConfig.close,
          variant: ThemeButtonVariant.neutral,
          enabled: true,
          busy: false,
          onPressed: widget.onClose,
        ),
        ThemeButtonWidget(
          label: SkinSelectTextsConfig.choose,
          variant: ThemeButtonVariant.primary,
          enabled: true,
          busy: false,
          onPressed: _choose,
        ),
      ],
    );
  }
}
