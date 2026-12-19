import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/world/services/world_quality_service.dart';

bool _run({
  required WorldQualityService service,
  required double fps,
  required double seconds,
  required int limitFps,
}) {
  bool stepped = false;
  final int frames = (fps * seconds).round();
  for (int index = 0; index < frames; index++) {
    stepped = service.shouldStepDown(frameSeconds: 1 / fps, limitFps: limitFps) || stepped;
  }
  return stepped;
}

void main() {
  test('desce quando a média fica abaixo de 75% do limite', () {
    expect(_run(service: WorldQualityService(), fps: 20, seconds: 6, limitFps: 30), isTrue);
  });

  test('não desce quando segura o limite', () {
    expect(_run(service: WorldQualityService(), fps: 29, seconds: 12, limitFps: 30), isFalse);
  });

  test('sem limite mira 60 FPS', () {
    expect(_run(service: WorldQualityService(), fps: 40, seconds: 6, limitFps: 0), isTrue);
    expect(_run(service: WorldQualityService(), fps: 55, seconds: 12, limitFps: 0), isFalse);
  });
}
