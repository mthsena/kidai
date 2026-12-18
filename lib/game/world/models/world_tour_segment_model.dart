enum WorldTourSegmentKind {
  steer,
  curve,
  pause,
}

final class WorldTourSegmentModel {
  final WorldTourSegmentKind kind;
  final double headingDegrees;
  final double seconds;
  final bool running;

  const WorldTourSegmentModel({
    required this.kind,
    required this.headingDegrees,
    required this.seconds,
    required this.running,
  });
}
