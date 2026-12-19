import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:three_js/three_js.dart' as three;

import '../../settings/models/settings_model.dart';
import '../../settings/models/settings_resolution_model.dart';
import '../../settings/models/settings_shadow_model.dart';
import '../../theme/configs/theme_scale_config.dart';
import '../configs/render_config.dart';

class RenderLightingService {
  final List<three.HemisphereLight> _hemispheres = [];
  final List<three.DirectionalLight> _suns = [];

  three.Settings settings({
    required SettingsModel quality,
  }) {
    return three.Settings(
      antialias: true,
      enableShadowMap: quality.shadow != SettingsShadow.off,
      shadowMapType: _shadowType(shadow: quality.shadow),
      colorSpace: three.ColorSpace.linear,
      clearColor: RenderConfig.sky,
      screenResolution: _resolution(resolution: quality.resolution),
    );
  }

  void addSky({
    required three.Scene scene,
    required int fogColor,
    required double fogNear,
    required double fogFar,
  }) {
    scene.background = three.Color.fromHex32(RenderConfig.sky);
    scene.fog = three.Fog(fogColor, fogNear, fogFar);
  }

  void addLights({
    required three.Scene scene,
    required double shadowExtent,
    required SettingsModel quality,
  }) {
    final three.HemisphereLight hemisphere = three.HemisphereLight(
      RenderConfig.sky,
      RenderConfig.hemisphereGround,
      RenderConfig.hemisphereIntensity,
    );
    scene.add(hemisphere);
    _hemispheres.add(hemisphere);
    final three.DirectionalLight sun = three.DirectionalLight(
      RenderConfig.sunlight,
      RenderConfig.sunIntensity,
    );
    sun.position.setValues(RenderConfig.sunX, RenderConfig.sunY, RenderConfig.sunZ);
    sun.castShadow = true;
    final three.LightShadow shadow = sun.shadow!;
    final double size = _shadowMapSize(shadow: quality.shadow);
    shadow.mapSize.setValues(size, size);
    shadow.bias = RenderConfig.shadowBias;
    shadow.normalBias = RenderConfig.shadowNormalBias;
    final three.Camera shadowCamera = shadow.camera!;
    shadowCamera.left = -shadowExtent;
    shadowCamera.right = shadowExtent;
    shadowCamera.top = shadowExtent;
    shadowCamera.bottom = -shadowExtent;
    shadowCamera.near = RenderConfig.shadowNear;
    shadowCamera.far = RenderConfig.shadowFar;
    shadowCamera.updateProjectionMatrix();
    scene.add(sun);
    scene.add(sun.target);
    _suns.add(sun);
    applyBrightness(brightness: quality.brightness);
  }

  void applyBrightness({
    required double brightness,
  }) {
    for (final three.HemisphereLight hemisphere in _hemispheres) {
      hemisphere.intensity = RenderConfig.hemisphereIntensity * brightness;
    }
    for (final three.DirectionalLight sun in _suns) {
      sun.intensity = RenderConfig.sunIntensity * brightness;
    }
  }

  bool applyShadow({
    required three.Renderer renderer,
    required SettingsShadow shadow,
  }) {
    final bool enabled = shadow != SettingsShadow.off;
    final int type = _shadowType(shadow: shadow);
    final bool changed = renderer.shadowMap.enabled != enabled || renderer.shadowMap.type != type;
    renderer.shadowMap.enabled = enabled;
    renderer.shadowMap.type = type;
    final double size = _shadowMapSize(shadow: shadow);
    for (final three.DirectionalLight sun in _suns) {
      final three.LightShadow light = sun.shadow!;
      if (light.mapSize.x == size) {
        continue;
      }
      light.map?.dispose();
      light.map = null;
      light.mapSize.setValues(size, size);
    }
    return changed;
  }

  void dispose() {
    _hemispheres.clear();
    _suns.clear();
  }

  int _shadowType({
    required SettingsShadow shadow,
  }) {
    return shadow == SettingsShadow.soft ? three.PCFSoftShadowMap : three.PCFShadowMap;
  }

  double _shadowMapSize({
    required SettingsShadow shadow,
  }) {
    return shadow == SettingsShadow.soft ? RenderConfig.softShadowMapSize : RenderConfig.simpleShadowMapSize;
  }

  double _resolution({
    required SettingsResolution resolution,
  }) {
    final ui.FlutterView view = ui.PlatformDispatcher.instance.views.first;
    final double scale = ThemeScaleConfig.scaleOf(size: view.physicalSize / view.devicePixelRatio);
    final double ratio = view.devicePixelRatio * scale;
    if (resolution == SettingsResolution.native) {
      return ratio;
    }
    final double physicalShortSide = math.min(view.physicalSize.width, view.physicalSize.height);
    return ratio * math.min(1, resolution.height / physicalShortSide);
  }
}
