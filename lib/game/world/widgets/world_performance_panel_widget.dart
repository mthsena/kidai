import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/configs/theme_typography_config.dart';
import '../../../core/theme/widgets/theme_glass_widget.dart';
import '../configs/world_performance_config.dart';
import '../configs/world_texts_config.dart';
import '../models/world_performance_model.dart';

class WorldPerformancePanelWidget extends StatelessWidget {
  final WorldPerformanceModel performance;

  const WorldPerformancePanelWidget({
    required this.performance,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool onTarget = performance.p95Ms <= WorldPerformanceConfig.frameBudgetMs * 1.1;
    return ThemeGlassWidget(
      borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusSm),
      child: Padding(
        padding: const EdgeInsets.all(ThemeSizesConfig.spaceMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(WorldTextsConfig.performanceTitle, style: ThemeTypographyConfig.label),
            Text(
              '${WorldTextsConfig.fps} ${performance.fps.toStringAsFixed(1)}',
              style: ThemeTypographyConfig.subtitle.copyWith(
                color: onTarget ? ThemeColorsConfig.secondary : ThemeColorsConfig.coral,
              ),
            ),
            _line(label: WorldTextsConfig.frameAverage, value: '${performance.averageMs.toStringAsFixed(2)} ms'),
            _line(label: WorldTextsConfig.frameP95, value: '${performance.p95Ms.toStringAsFixed(2)} ms'),
            _line(label: WorldTextsConfig.frameWorst, value: '${performance.worstMs.toStringAsFixed(2)} ms'),
            _line(label: WorldTextsConfig.drawCalls, value: '${performance.drawCalls}'),
            _line(label: WorldTextsConfig.triangles, value: '${performance.triangles}'),
            _line(label: WorldTextsConfig.memory, value: '${performance.geometries} / ${performance.textures}'),
            _line(label: WorldTextsConfig.appMemory, value: '${performance.memoryMb.toStringAsFixed(0)} MB'),
            _line(label: WorldTextsConfig.crowd, value: '${performance.characters}'),
          ],
        ),
      ),
    );
  }

  Widget _line({
    required String label,
    required String value,
  }) {
    return Text('$label: $value', style: ThemeTypographyConfig.caption);
  }
}
