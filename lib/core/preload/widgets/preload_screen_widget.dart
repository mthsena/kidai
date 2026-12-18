import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../theme/configs/theme_background_config.dart';
import '../../theme/configs/theme_colors_config.dart';
import '../../theme/configs/theme_sizes_config.dart';
import '../../theme/configs/theme_typography_config.dart';
import '../../theme/widgets/theme_background_widget.dart';
import '../../theme/widgets/theme_panel_widget.dart';
import '../configs/preload_config.dart';
import '../configs/preload_texts_config.dart';
import '../models/preload_progress_model.dart';

class PreloadScreenWidget extends StatelessWidget {
  final String background;
  final String title;
  final PreloadProgressModel progress;
  final String message;
  final String version;

  const PreloadScreenWidget({
    required this.title,
    required this.progress,
    required this.message,
    required this.version,
    this.background = ThemeBackgroundConfig.loading,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final bool showShine = !reducedMotion && !progress.isComplete;
    final int percent = (progress.value.clamp(0, 1) * 100).round();
    return ThemeBackgroundWidget(
      asset: background,
      child: SafeArea(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(ThemeSizesConfig.spaceXl),
                child: ThemePanelWidget(
                  child: SizedBox(
                    width: PreloadConfig.barWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          label: '$title. ${progress.step}',
                          value: percent > 0 ? '$percent%' : '',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusMd),
                            child: SizedBox(
                              width: double.infinity,
                              height: PreloadConfig.barHeight,
                              child: ColoredBox(
                                color: ThemeColorsConfig.primary,
                                child: Skeletonizer.zone(
                                  enabled: showShine,
                                  effect: const ShimmerEffect(
                                    baseColor: ThemeColorsConfig.primary,
                                    highlightColor: ThemeColorsConfig.primaryGlow,
                                    duration: PreloadConfig.barShine,
                                  ),
                                  child: showShine
                                      ? const Bone(width: double.infinity, height: double.infinity)
                                      : const SizedBox.expand(),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: ThemeSizesConfig.spaceMd),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            for (final String phrase in PreloadTextsConfig.messages)
                              ExcludeSemantics(
                                child: Opacity(
                                  opacity: 0,
                                  child: RichText(
                                    textScaler: MediaQuery.textScalerOf(context),
                                    textAlign: TextAlign.center,
                                    text: TextSpan(text: phrase, style: ThemeTypographyConfig.subtitle),
                                  ),
                                ),
                              ),
                            AnimatedSwitcher(
                              duration: reducedMotion ? Duration.zero : PreloadConfig.messageFade,
                              child: Text(
                                message,
                                key: ValueKey<String>(message),
                                style: ThemeTypographyConfig.subtitle,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (version.isNotEmpty)
              Positioned(
                right: ThemeSizesConfig.spaceLg,
                bottom: ThemeSizesConfig.spaceMd,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ThemeColorsConfig.glassBorder,
                    borderRadius: BorderRadius.circular(ThemeSizesConfig.radiusSm),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ThemeSizesConfig.spaceSm,
                      vertical: ThemeSizesConfig.spaceXs,
                    ),
                    child: Text(version, style: ThemeTypographyConfig.caption),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
