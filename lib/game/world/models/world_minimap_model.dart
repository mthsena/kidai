final class WorldMinimapModel {
  final double x;
  final double z;
  final double heading;

  const WorldMinimapModel({
    required this.x,
    required this.z,
    required this.heading,
  });

  static const WorldMinimapModel origin = WorldMinimapModel(x: 0, z: 0, heading: 0);
}
