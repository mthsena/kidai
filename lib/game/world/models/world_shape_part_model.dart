enum WorldShapeKind {
  sphere,
  cylinder,
  taperedCylinder,
  cone,
  box,
  dodecahedron,
}

final class WorldShapePartModel {
  final WorldShapeKind shape;
  final int color;
  final bool tintedByProp;
  final double x;
  final double y;
  final double z;
  final double scaleX;
  final double scaleY;
  final double scaleZ;
  final double rotationZ;

  const WorldShapePartModel({
    required this.shape,
    required this.color,
    required this.tintedByProp,
    required this.x,
    required this.y,
    required this.z,
    required this.scaleX,
    required this.scaleY,
    required this.scaleZ,
    required this.rotationZ,
  });
}
