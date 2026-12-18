import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_typography_config.dart';
import '../models/world_nameplate_model.dart';

class WorldNameplateWidget extends StatelessWidget {
  final String nickname;
  final String mood;
  final WorldNameplateModel nameplate;

  const WorldNameplateWidget({
    required this.nickname,
    required this.mood,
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
              child: Text(
                mood.isEmpty ? nickname : '$nickname $mood',
                maxLines: 1,
                style: ThemeTypographyConfig.nameplate,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
