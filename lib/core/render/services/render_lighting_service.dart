import 'package:three_js/three_js.dart' as three;

import '../configs/render_config.dart';

class RenderLightingService {
  three.Settings settings() {
    return three.Settings(
      antialias: true,
      shadowMapType: three.PCFSoftShadowMap,
      colorSpace: three.ColorSpace.linear,
      clearColor: RenderConfig.sky,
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
  }) {
    scene.add(
      three.HemisphereLight(
        RenderConfig.sky,
        RenderConfig.hemisphereGround,
        RenderConfig.hemisphereIntensity,
      ),
    );
    final three.DirectionalLight sun = three.DirectionalLight(
      RenderConfig.sunlight,
      RenderConfig.sunIntensity,
    );
    sun.position.setValues(RenderConfig.sunX, RenderConfig.sunY, RenderConfig.sunZ);
    sun.castShadow = true;
    final three.LightShadow shadow = sun.shadow!;
    shadow.mapSize.setValues(RenderConfig.shadowMapSize, RenderConfig.shadowMapSize);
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
  }
}
