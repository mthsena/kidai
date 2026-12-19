import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/configs/theme_colors_config.dart';
import '../../../core/theme/configs/theme_sizes_config.dart';
import '../../../core/theme/widgets/theme_glass_scope_widget.dart';
import '../configs/world_hud_config.dart';
import '../configs/world_palette_config.dart';
import '../configs/world_scene_config.dart';
import '../configs/world_texts_config.dart';
import '../models/world_minimap_model.dart';
import '../models/world_prop_model.dart';

class WorldMinimapWidget extends StatelessWidget {
  final List<WorldPropModel> props;
  final WorldMinimapModel player;
  final double size;

  const WorldMinimapWidget({
    required this.props,
    required this.player,
    required this.size,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: WorldTextsConfig.minimap,
      image: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: ThemeColorsConfig.shadow,
              blurRadius: ThemeSizesConfig.shadowBlur,
              offset: Offset(0, ThemeSizesConfig.shadowOffset),
            ),
          ],
        ),
        child: ClipOval(
          child: BackdropFilter(
            enabled: ThemeGlassScopeWidget.blurredOf(context),
            filter: ImageFilter.blur(sigmaX: ThemeSizesConfig.glassBlur, sigmaY: ThemeSizesConfig.glassBlur),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ThemeGlassScopeWidget.glassOf(context),
                border: Border.all(color: ThemeColorsConfig.glassBorder, width: ThemeSizesConfig.borderWidth),
              ),
              child: CustomPaint(
                painter: _WorldMinimapPainter(props: props, player: player),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WorldMinimapPainter extends CustomPainter {
  final List<WorldPropModel> props;
  final WorldMinimapModel player;

  _WorldMinimapPainter({
    required this.props,
    required this.player,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double scale = (size.shortestSide / 2 - ThemeSizesConfig.spaceXs) / WorldSceneConfig.groundRadius;
    Offset place(double x, double z) {
      return center + Offset(x * scale, z * scale);
    }

    final Paint paint = Paint()..isAntiAlias = true;
    canvas.drawCircle(center, WorldSceneConfig.groundRadius * scale, paint..color = _color(WorldPaletteConfig.grass));
    final double pathRadius = (WorldSceneConfig.pathInnerRadius + WorldSceneConfig.pathOuterRadius) / 2 * scale;
    canvas.drawCircle(
      center,
      pathRadius,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = (WorldSceneConfig.pathOuterRadius - WorldSceneConfig.pathInnerRadius) * scale
        ..color = _color(WorldPaletteConfig.path),
    );
    canvas.drawCircle(center, WorldSceneConfig.pondRadius * scale, paint..color = _color(WorldPaletteConfig.water));
    for (final WorldPropModel prop in props) {
      if (prop.kind == WorldPropKind.flower) {
        continue;
      }
      final double radius = prop.kind.isTree ? WorldHudConfig.minimapTreeRadius : WorldHudConfig.minimapPropRadius;
      final int color = prop.kind.isTree ? WorldPaletteConfig.pine : WorldPaletteConfig.trunk;
      canvas.drawCircle(place(prop.x, prop.z), radius, paint..color = _color(color));
    }
    _drawPlayer(canvas: canvas, at: place(player.x, player.z));
  }

  void _drawPlayer({
    required Canvas canvas,
    required Offset at,
  }) {
    const double half = WorldHudConfig.minimapPlayerSize / 2;
    final Path arrow = Path()
      ..moveTo(0, -half)
      ..lineTo(half * 0.8, half)
      ..lineTo(0, half * 0.45)
      ..lineTo(-half * 0.8, half)
      ..close();
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(math.pi - player.heading);
    canvas.drawPath(arrow, Paint()..color = ThemeColorsConfig.primary);
    canvas.drawPath(
      arrow,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ThemeSizesConfig.panelRim
        ..strokeJoin = StrokeJoin.round
        ..color = ThemeColorsConfig.ink,
    );
    canvas.restore();
  }

  Color _color(int rgb) {
    return Color(ThemeColorsConfig.opaqueAlpha | rgb);
  }

  @override
  bool shouldRepaint(_WorldMinimapPainter oldDelegate) {
    return oldDelegate.player != player || oldDelegate.props != props;
  }
}
