import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/models/theme_button_variant_model.dart';
import '../../../core/theme/widgets/theme_button_widget.dart';
import '../../../core/theme/widgets/theme_window_widget.dart';
import '../configs/mood_config.dart';
import '../configs/mood_emoji_config.dart';
import '../configs/mood_texts_config.dart';
import '../models/mood_emoji_model.dart';

class MoodPickerWidget extends StatefulWidget {
  final List<String> moods;
  final int tone;
  final void Function(String mood, int tone) onSelect;
  final VoidCallback onClear;
  final VoidCallback onClose;

  const MoodPickerWidget({
    required this.moods,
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
  MoodEmojiModel _toned = const MoodEmojiModel(base: '', tones: []);

  void _showTones(MoodEmojiModel emoji) {
    if (!emoji.hasTones) {
      return;
    }
    setState(() {
      _toned = emoji;
    });
  }

  String get _title {
    if (widget.moods.isEmpty) {
      return MoodTextsConfig.title;
    }
    return '${MoodTextsConfig.title} ${widget.moods.join(' ')}';
  }

  @override
  Widget build(BuildContext context) {
    const List<MoodEmojiModel> emojis = MoodEmojiConfig.all;
    return ThemeWindowWidget(
      title: _title,
      closeLabel: MoodTextsConfig.close,
      onClose: widget.onClose,
      tabs: const [],
      bodyHeight: ThemeSizesConfig.windowBodyHeight,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ThemeSizesConfig.spaceSm,
        children: [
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
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: MoodConfig.cellSize,
              ),
              itemCount: emojis.length,
              itemBuilder: (BuildContext context, int index) {
                return _cell(emoji: emojis[index], tone: widget.tone, selected: false);
              },
            ),
          ),
        ],
      ),
      actions: [
        ThemeButtonWidget(
          label: MoodTextsConfig.clear,
          variant: ThemeButtonVariant.neutral,
          enabled: widget.moods.isNotEmpty,
          busy: false,
          onPressed: widget.onClear,
        ),
        ThemeButtonWidget(
          label: MoodTextsConfig.closeButton,
          variant: ThemeButtonVariant.primary,
          enabled: true,
          busy: false,
          onPressed: widget.onClose,
        ),
      ],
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
