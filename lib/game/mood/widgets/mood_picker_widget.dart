import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_icons_config.dart';
import '../../../core/theme/configs/theme_layout_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_icon_button_widget.dart';
import '../../../core/theme/widgets/theme_panel_widget.dart';
import '../configs/mood_config.dart';
import '../configs/mood_texts_config.dart';
import '../models/mood_category_model.dart';
import '../models/mood_emoji_model.dart';

class MoodPickerWidget extends StatefulWidget {
  final String mood;
  final int tone;
  final void Function(String mood, int tone) onSelect;
  final VoidCallback onClear;
  final VoidCallback onClose;

  const MoodPickerWidget({
    required this.mood,
    required this.tone,
    required this.onSelect,
    required this.onClear,
    required this.onClose,
    super.key,
  });

  @override
  State<MoodPickerWidget> createState() {
    return _MoodPickerWidgetState();
  }
}

class _MoodPickerWidgetState extends State<MoodPickerWidget> {
  MoodCategory _category = MoodCategory.smileys;
  MoodEmojiModel _toned = const MoodEmojiModel(base: '', tones: []);

  void _showCategory(MoodCategory category) {
    setState(() {
      _category = category;
      _toned = const MoodEmojiModel(base: '', tones: []);
    });
  }

  void _showTones(MoodEmojiModel emoji) {
    if (!emoji.hasTones) {
      return;
    }
    setState(() {
      _toned = emoji;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<MoodEmojiModel> emojis = _category.emojis;
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: MoodTextsConfig.close,
            button: true,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onClose),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(ThemeLayoutConfig.screenPadding(context)),
            child: Align(
              alignment: Alignment.centerRight,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: MoodConfig.panelWidth,
                  maxHeight: MoodConfig.panelMaxHeight,
                ),
                child: ThemePanelWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ThemeSizesConfig.spaceMd,
                    children: [
                      Row(
                        spacing: ThemeSizesConfig.spaceMd,
                        children: [
                          const Expanded(child: Text(MoodTextsConfig.title, style: ThemeTypographyConfig.title)),
                          if (widget.mood.isNotEmpty) ...[
                            Text(widget.mood, style: const TextStyle(fontSize: MoodConfig.emojiSize)),
                          ],
                          ThemeIconButtonWidget(
                            icon: ThemeIconsConfig.x,
                            semanticLabel: MoodTextsConfig.clear,
                            variant: ThemeButtonVariant.neutral,
                            onPressed: widget.onClear,
                          ),
                        ],
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          spacing: ThemeSizesConfig.spaceXs,
                          children: [
                            for (final MoodCategory category in MoodCategory.values) _tab(category: category),
                          ],
                        ),
                      ),
                      if (_toned.hasTones) ...[
                        Semantics(
                          label: MoodTextsConfig.tones,
                          container: true,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (int tone = 0; tone <= _toned.tones.length; tone++)
                                _cell(emoji: _toned, tone: tone, selected: tone == widget.tone),
                            ],
                          ),
                        ),
                      ],
                      Expanded(
                        child: GridView.builder(
                          key: PageStorageKey<MoodCategory>(_category),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: MoodConfig.columns,
                          ),
                          itemCount: emojis.length,
                          itemBuilder: (BuildContext context, int index) {
                            return _cell(emoji: emojis[index], tone: widget.tone, selected: false);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tab({
    required MoodCategory category,
  }) {
    final bool selected = category == _category;
    return Semantics(
      label: category.label,
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: Tooltip(
        message: category.label,
        child: InkWell(
          onTap: () {
            _showCategory(category);
          },
          borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusMd),
          child: AnimatedContainer(
            duration: ThemeSizesConfig.motionShort,
            width: MoodConfig.cellSize,
            height: MoodConfig.cellSize,
            decoration: BoxDecoration(
              color: selected ? ThemeColorsConfig.secondary : ThemeColorsConfig.highlightClear,
              borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusMd),
            ),
            child: Icon(
              category.icon,
              size: ThemeSizesConfig.iconSize,
              color: selected ? ThemeColorsConfig.onSecondary : ThemeColorsConfig.ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell({
    required MoodEmojiModel emoji,
    required int tone,
    required bool selected,
  }) {
    final String value = emoji.withTone(tone: tone);
    return Semantics(
      label: value,
      button: true,
      selected: selected,
      excludeSemantics: true,
      child: InkWell(
        onTap: () {
          widget.onSelect(value, emoji.hasTones ? tone : widget.tone);
        },
        onLongPress: () {
          _showTones(emoji);
        },
        borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusMd),
        child: Container(
          width: MoodConfig.cellSize,
          height: MoodConfig.cellSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? ThemeColorsConfig.highlight : ThemeColorsConfig.highlightClear,
            borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusMd),
          ),
          child: Text(value, style: const TextStyle(fontSize: MoodConfig.emojiSize)),
        ),
      ),
    );
  }
}
