import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/world/configs/world_performance_config.dart';
import 'package:skooland/game/world/models/world_performance_model.dart';
import 'package:skooland/game/world/services/world_performance_service.dart';

void main() {
  test('calcula FPS, média, 95% e pior quadro da janela', () {
    final WorldPerformanceService service = WorldPerformanceService();
    for (int index = 0; index < 94; index++) {
      service.record(deltaSeconds: 1 / 60);
    }
    for (int index = 0; index < 6; index++) {
      service.record(deltaSeconds: 0.05);
    }
    final WorldPerformanceModel snapshot = service.snapshot(
      drawCalls: 40,
      triangles: 9000,
      geometries: 12,
      textures: 3,
      characters: 5,
      memoryMb: 210,
    );
    expect(snapshot.worstMs, closeTo(50, 0.001));
    expect(snapshot.p95Ms, closeTo(50, 0.001));
    expect(snapshot.averageMs, closeTo((94 * 1000 / 60 + 6 * 50) / 100, 0.001));
    expect(snapshot.fps, closeTo(1000 / snapshot.averageMs, 0.001));
    expect(snapshot.drawCalls, 40);
    expect(snapshot.characters, 5);
    expect(snapshot.memoryMb, 210);
  });

  test('mantém só a janela mais recente de quadros', () {
    final WorldPerformanceService service = WorldPerformanceService();
    for (int index = 0; index < WorldPerformanceConfig.windowFrames; index++) {
      service.record(deltaSeconds: 0.1);
    }
    for (int index = 0; index < WorldPerformanceConfig.windowFrames; index++) {
      service.record(deltaSeconds: 1 / 60);
    }
    final WorldPerformanceModel snapshot = service.snapshot(
      drawCalls: 0,
      triangles: 0,
      geometries: 0,
      textures: 0,
      characters: 0,
      memoryMb: 0,
    );
    expect(service.sampleCount, WorldPerformanceConfig.windowFrames);
    expect(snapshot.worstMs, closeTo(1000 / 60, 0.001));
  });

  test('sem quadros devolve o estado vazio', () {
    expect(
      WorldPerformanceService().snapshot(
        drawCalls: 1,
        triangles: 1,
        geometries: 1,
        textures: 1,
        characters: 0,
        memoryMb: 0,
      ),
      WorldPerformanceModel.empty,
    );
  });

  test('ignora pausas do app em segundo plano', () {
    final WorldPerformanceService service = WorldPerformanceService();
    service.record(deltaSeconds: 1 / 60);
    service.record(deltaSeconds: 18);
    expect(service.sampleCount, 1);
  });
}
