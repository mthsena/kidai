import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/world/services/world_static_batch_service.dart';
import 'package:three_js/three_js.dart' as three;

void main() {
  late WorldStaticBatchService service;
  late three.BufferGeometry box;
  late three.MeshBasicMaterial red;
  late three.MeshBasicMaterial blue;

  setUp(() {
    service = WorldStaticBatchService();
    box = three.BoxGeometry();
    red = three.MeshBasicMaterial({three.MaterialProperty.color: 0xFF0000});
    blue = three.MeshBasicMaterial({three.MaterialProperty.color: 0x0000FF});
  });

  tearDown(() {
    service.dispose();
    box.dispose();
  });

  test('junta as peças do mesmo material numa malha só, já na posição do mundo', () {
    final three.Group root = three.Group();
    final three.Mesh left = three.Mesh(box, red);
    left.position.x = -5;
    final three.Mesh right = three.Mesh(box, red);
    right.position.x = 5;
    root.add(left);
    root.add(right);
    final three.Group batched = service.merge(root: root);
    expect(batched.children.length, 1);
    final three.Mesh mesh = batched.children.first as three.Mesh;
    final three.BufferAttribute position = mesh.geometry!.attributes['position'] as three.BufferAttribute;
    final three.BufferAttribute index = mesh.geometry!.getIndex()!;
    final three.BufferAttribute boxPosition = box.attributes['position'] as three.BufferAttribute;
    expect(position.count, boxPosition.count * 2);
    expect(index.count, box.getIndex()!.count * 2);
    double minX = double.infinity;
    double maxX = -double.infinity;
    for (int vertex = 0; vertex < position.count; vertex++) {
      final double x = position.getX(vertex)!.toDouble();
      minX = x < minX ? x : minX;
      maxX = x > maxX ? x : maxX;
    }
    expect(minX, closeTo(-5.5, 1e-6));
    expect(maxX, closeTo(5.5, 1e-6));
    expect(service.sourceCount, 2);
  });

  test('separa por material e por sombra', () {
    final three.Group root = three.Group();
    root.add(three.Mesh(box, red));
    root.add(three.Mesh(box, blue));
    final three.Mesh shadowed = three.Mesh(box, red);
    shadowed.castShadow = true;
    root.add(shadowed);
    final three.Group batched = service.merge(root: root);
    expect(batched.children.length, 3);
    expect(service.batchCount, 3);
  });
}
