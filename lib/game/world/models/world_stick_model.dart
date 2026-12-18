final class WorldStickModel {
  final double x;
  final double y;
  final bool touching;

  const WorldStickModel({
    required this.x,
    required this.y,
    required this.touching,
  });

  static const WorldStickModel center = WorldStickModel(x: 0, y: 0, touching: false);
}
