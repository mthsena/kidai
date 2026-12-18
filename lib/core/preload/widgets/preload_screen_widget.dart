import 'package:material_ui/material_ui.dart';

import '../../theme/configs/theme_colors_config.dart';
import '../../theme/configs/theme_sizes_config.dart';
import '../../theme/configs/theme_typography_config.dart';
import '../configs/preload_config.dart';
import '../models/preload_progress_model.dart';

class PreloadScreenWidget extends StatelessWidget {
  final String title;
  final PreloadProgressModel progress;
  final String message;
  final String version;

  const PreloadScreenWidget({
    required this.title,
    required this.progress,
    required this.message,
    required this.version,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final int percent = (progress.value.clamp(0, 1) * 100).round();
    return ColoredBox(
      color: ThemeColorsConfig.sky,
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: ThemeTypographyConfig.title),
                    const SizedBox(height: PreloadConfig.titleSpacing),
                    Semantics(
                      label: progress.step,
                      value: '$percent%',
                      child: SizedBox(
                        width: PreloadConfig.barWidth,
                        height: PreloadConfig.barHeight,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: ThemeColorsConfig.surface,
                            borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusMd),
                            border: Border.all(color: ThemeColorsConfig.outline, width: ThemeSizesConfig.borderWidth),
                            boxShadow: const [
                              BoxShadow(
                                color: ThemeColorsConfig.outline,
                                offset: Offset(0, ThemeSizesConfig.buttonDepth),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusMd),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(end: progress.value.clamp(0, 1)),
                              duration: reducedMotion ? Duration.zero : PreloadConfig.barFill,
                              curve: Curves.easeOut,
                              builder: _buildFill,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: ThemeSizesConfig.spaceLg),
                    Text('$percent%', style: ThemeTypographyConfig.subtitle),
                    const SizedBox(height: ThemeSizesConfig.spaceXs),
                    Text(progress.step, style: ThemeTypographyConfig.body),
                    const SizedBox(height: ThemeSizesConfig.spaceXl),
                    Text(message, style: ThemeTypographyConfig.subtitle, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            if (version.isNotEmpty) ...[
              Positioned(
                right: ThemeSizesConfig.spaceLg,
                bottom: ThemeSizesConfig.spaceMd,
                child: Text(version, style: ThemeTypographyConfig.caption),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFill(BuildContext context, double value, Widget? child) {
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value,
        heightFactor: 1,
        child: const ColoredBox(color: ThemeColorsConfig.primary),
      ),
    );
  }
}
