final class RenderOrbitModel {
  final double targetX;
  final double targetY;
  final double targetZ;
  final double offsetY;
  final double offsetZ;
  final double fieldOfView;
  final double near;
  final double far;
  final double minDistance;
  final double maxDistance;
  final double minPolarAngle;
  final double maxPolarAngle;
  final double rotateSpeed;
  final double zoomSpeed;
  final bool damping;
  final double dampingFactor;
  final double zoomSmoothing;

  const RenderOrbitModel({
    required this.targetX,
    required this.targetY,
    required this.targetZ,
    required this.offsetY,
    required this.offsetZ,
    required this.fieldOfView,
    required this.near,
    required this.far,
    required this.minDistance,
    required this.maxDistance,
    required this.minPolarAngle,
    required this.maxPolarAngle,
    required this.rotateSpeed,
    required this.zoomSpeed,
    required this.damping,
    required this.dampingFactor,
    required this.zoomSmoothing,
  });
}
