class WorldNameplateModel {
  final double x;
  final double y;
  final bool visible;

  const WorldNameplateModel({
    required this.x,
    required this.y,
    required this.visible,
  });

  factory WorldNameplateModel.hidden() {
    return const WorldNameplateModel(x: 0, y: 0, visible: false);
  }
}
