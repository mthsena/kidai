import '../models/world_status_model.dart';

class WorldStatusOrderService {
  List<WorldStatus> sync({
    required List<WorldStatus> current,
    required Set<WorldStatus> active,
  }) {
    return [
      for (final WorldStatus status in current)
        if (active.contains(status)) status,
      for (final WorldStatus status in active)
        if (!current.contains(status)) status,
    ];
  }
}
