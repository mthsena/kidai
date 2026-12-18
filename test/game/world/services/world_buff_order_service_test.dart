import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/world/models/world_buff_model.dart';
import 'package:skooland/game/world/services/world_buff_order_service.dart';

void main() {
  final WorldBuffOrderService service = WorldBuffOrderService();

  test('o buff ativado primeiro fica à esquerda e o mais recente entra à direita', () {
    List<WorldBuff> order = service.sync(current: [], active: {WorldBuff.mood});
    order = service.sync(current: order, active: {WorldBuff.mood, WorldBuff.running});
    expect(order, [WorldBuff.mood, WorldBuff.running]);
  });

  test('desligar tira da fila e religar volta pelo fim', () {
    List<WorldBuff> order = [WorldBuff.running, WorldBuff.mood];
    order = service.sync(current: order, active: {WorldBuff.mood});
    expect(order, [WorldBuff.mood]);
    order = service.sync(current: order, active: {WorldBuff.mood, WorldBuff.running});
    expect(order, [WorldBuff.mood, WorldBuff.running]);
  });

  test('manter ativo não muda a posição', () {
    final List<WorldBuff> order = service.sync(
      current: [WorldBuff.running, WorldBuff.mood],
      active: {WorldBuff.mood, WorldBuff.running},
    );
    expect(order, [WorldBuff.running, WorldBuff.mood]);
  });
}
