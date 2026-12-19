import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/world/models/world_status_model.dart';
import 'package:skooland/game/world/services/world_status_order_service.dart';

void main() {
  final WorldStatusOrderService service = WorldStatusOrderService();

  test('o status ativado primeiro fica à esquerda e o mais recente entra à direita', () {
    List<WorldStatus> order = service.sync(current: [], active: {WorldStatus.mood});
    order = service.sync(current: order, active: {WorldStatus.mood, WorldStatus.running});
    expect(order, [WorldStatus.mood, WorldStatus.running]);
  });

  test('desligar tira da fila e religar volta pelo fim', () {
    List<WorldStatus> order = [WorldStatus.running, WorldStatus.mood];
    order = service.sync(current: order, active: {WorldStatus.mood});
    expect(order, [WorldStatus.mood]);
    order = service.sync(current: order, active: {WorldStatus.mood, WorldStatus.running});
    expect(order, [WorldStatus.mood, WorldStatus.running]);
  });

  test('manter ativo não muda a posição', () {
    final List<WorldStatus> order = service.sync(
      current: [WorldStatus.running, WorldStatus.mood],
      active: {WorldStatus.mood, WorldStatus.running},
    );
    expect(order, [WorldStatus.running, WorldStatus.mood]);
  });
}
