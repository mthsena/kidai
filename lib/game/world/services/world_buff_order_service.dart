import '../models/world_buff_model.dart';

class WorldBuffOrderService {
  List<WorldBuff> sync({
    required List<WorldBuff> current,
    required Set<WorldBuff> active,
  }) {
    return [
      for (final WorldBuff buff in current)
        if (active.contains(buff)) buff,
      for (final WorldBuff buff in active)
        if (!current.contains(buff)) buff,
    ];
  }
}
