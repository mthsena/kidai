import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_typography_config.dart';
import '../../mood/configs/mood_config.dart';
import '../configs/world_hud_config.dart';
import '../models/world_nameplate_model.dart';

class WorldNameplateWidget extends StatelessWidget {
  final String nickname;
  final List<String> moods;
  final WorldNameplateModel nameplate;

  const WorldNameplateWidget({
    required this.nickname,
    required this.moods,
    required this.nameplate,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(builder: _buildPlate),
    );
  }

  Widget _buildPlate(BuildContext context, BoxConstraints constraints) {
    return Stack(
      children: [
        if (nameplate.visible) ...[
          Positioned(
            left: nameplate.x * constraints.maxWidth,
            top: nameplate.y * constraints.maxHeight,
            child: FractionalTranslation(
              translation: const Offset(-0.5, -1),
              child: Padding(
                padding: const EdgeInsets.only(bottom: WorldHudConfig.nameplateGap),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: WorldHudConfig.nameplateGap,
                  children: [
                    if (moods.isNotEmpty) ...[
                      Text(
                        moods.join(' '),
                        maxLines: 1,
                        style: ThemeTypographyConfig.nameplate.copyWith(fontSize: MoodConfig.nameplateEmojiSize),
                      ),
                    ],
                    Text(nickname, maxLines: 1, style: ThemeTypographyConfig.nameplate),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
