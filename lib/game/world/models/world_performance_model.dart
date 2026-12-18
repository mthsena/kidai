final class WorldPerformanceModel {
  final double fps;
  final double averageMs;
  final double p95Ms;
  final double worstMs;
  final int drawCalls;
  final int triangles;
  final int geometries;
  final int textures;

  const WorldPerformanceModel({
    required this.fps,
    required this.averageMs,
    required this.p95Ms,
    required this.worstMs,
    required this.drawCalls,
    required this.triangles,
    required this.geometries,
    required this.textures,
  });

  static const WorldPerformanceModel empty = WorldPerformanceModel(
    fps: 0,
    averageMs: 0,
    p95Ms: 0,
    worstMs: 0,
    drawCalls: 0,
    triangles: 0,
    geometries: 0,
    textures: 0,
  );
}
