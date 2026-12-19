import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_typography_config.dart';

class WorldFpsWidget extends StatelessWidget {
  final String label;

  const WorldFpsWidget({
    required this.label,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Text(label, maxLines: 1, style: ThemeTypographyConfig.clock);
  }
}
