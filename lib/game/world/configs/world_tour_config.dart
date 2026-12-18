import '../models/world_tour_segment_model.dart';

abstract final class WorldTourConfig {
  static const double startX = -6.6;
  static const double startZ = -14.7;
  static const double startHeading = 0;
  static const double steerGain = 3;
  static const double curveTurn = 0.6;
  static const double sideSeconds = 1.6;
  static const double pauseSeconds = 1;
  static const double curveSeconds = 4;
  static const List<double> directions = [0, 45, 90, 135, 180, 225, 270, 315];

  static List<WorldTourSegmentModel> get segments {
    return [
      for (final double heading in directions)
        WorldTourSegmentModel(
          kind: WorldTourSegmentKind.steer,
          headingDegrees: heading,
          seconds: sideSeconds,
          running: false,
        ),
      const WorldTourSegmentModel(
        kind: WorldTourSegmentKind.pause,
        headingDegrees: 0,
        seconds: pauseSeconds,
        running: false,
      ),
      for (final double heading in directions)
        WorldTourSegmentModel(
          kind: WorldTourSegmentKind.steer,
          headingDegrees: heading,
          seconds: sideSeconds,
          running: true,
        ),
      const WorldTourSegmentModel(
        kind: WorldTourSegmentKind.curve,
        headingDegrees: 0,
        seconds: curveSeconds,
        running: false,
      ),
      const WorldTourSegmentModel(
        kind: WorldTourSegmentKind.curve,
        headingDegrees: 0,
        seconds: curveSeconds,
        running: true,
      ),
      const WorldTourSegmentModel(
        kind: WorldTourSegmentKind.pause,
        headingDegrees: 0,
        seconds: pauseSeconds,
        running: false,
      ),
    ];
  }
}
