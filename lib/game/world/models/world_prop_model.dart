enum WorldPropKind {
  roundTree,
  blossomTree,
  goldTree,
  pineTree,
  bush,
  rock,
  flower,
  bench,
  lamp;

  bool get isTree {
    return this == roundTree || this == blossomTree || this == goldTree || this == pineTree;
  }
}

final class WorldPropModel {
  final WorldPropKind kind;
  final double x;
  final double z;
  final double scale;
  final double rotationY;
  final int color;

  const WorldPropModel({
    required this.kind,
    required this.x,
    required this.z,
    required this.scale,
    required this.rotationY,
    required this.color,
  });

  @override
  bool operator ==(Object other) {
    return other is WorldPropModel &&
        other.kind == kind &&
        other.x == x &&
        other.z == z &&
        other.scale == scale &&
        other.rotationY == rotationY &&
        other.color == color;
  }

  @override
  int get hashCode {
    return Object.hash(kind, x, z, scale, rotationY, color);
  }
}
