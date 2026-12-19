import 'dart:typed_data';

import 'package:three_js/three_js.dart' as three;

class WorldStaticBatchService {
  final List<three.BufferGeometry> _geometries = [];
  int _sourceCount = 0;

  int get batchCount {
    return _geometries.length;
  }

  int get sourceCount {
    return _sourceCount;
  }

  three.Group merge({
    required three.Object3D root,
  }) {
    root.updateMatrixWorld(true);
    final Map<String, List<three.Mesh>> buckets = {};
    root.traverse((three.Object3D node) {
      if (node is! three.Mesh) {
        return;
      }
      final three.Material material = node.material as three.Material;
      final String key = '${material.uuid}_${node.castShadow}_${node.receiveShadow}';
      buckets.putIfAbsent(key, () => []).add(node);
    });
    final three.Group batched = three.Group();
    for (final List<three.Mesh> meshes in buckets.values) {
      batched.add(_mergeBucket(meshes: meshes));
      _sourceCount += meshes.length;
    }
    return batched;
  }

  three.Mesh _mergeBucket({
    required List<three.Mesh> meshes,
  }) {
    int vertexTotal = 0;
    int indexTotal = 0;
    final List<three.BufferGeometry> placed = [];
    for (final three.Mesh mesh in meshes) {
      final three.BufferGeometry geometry = mesh.geometry!.clone();
      geometry.applyMatrix4(mesh.matrixWorld);
      placed.add(geometry);
      final int vertices = (geometry.attributes['position'] as three.BufferAttribute).count;
      vertexTotal += vertices;
      final three.BufferAttribute? index = geometry.getIndex();
      indexTotal += index == null ? vertices : index.count;
    }
    final Float32List positions = Float32List(vertexTotal * 3);
    final Float32List normals = Float32List(vertexTotal * 3);
    final Uint32List indices = Uint32List(indexTotal);
    int vertexOffset = 0;
    int indexOffset = 0;
    for (final three.BufferGeometry geometry in placed) {
      final three.BufferAttribute position = geometry.attributes['position'] as three.BufferAttribute;
      final three.BufferAttribute normal = geometry.attributes['normal'] as three.BufferAttribute;
      for (int vertex = 0; vertex < position.count; vertex++) {
        final int target = (vertexOffset + vertex) * 3;
        positions[target] = position.getX(vertex)!.toDouble();
        positions[target + 1] = position.getY(vertex)!.toDouble();
        positions[target + 2] = position.getZ(vertex)!.toDouble();
        normals[target] = normal.getX(vertex)!.toDouble();
        normals[target + 1] = normal.getY(vertex)!.toDouble();
        normals[target + 2] = normal.getZ(vertex)!.toDouble();
      }
      final three.BufferAttribute? index = geometry.getIndex();
      if (index == null) {
        for (int vertex = 0; vertex < position.count; vertex++) {
          indices[indexOffset + vertex] = vertexOffset + vertex;
        }
        indexOffset += position.count;
      } else {
        for (int item = 0; item < index.count; item++) {
          indices[indexOffset + item] = vertexOffset + index.getX(item)!.toInt();
        }
        indexOffset += index.count;
      }
      vertexOffset += position.count;
      geometry.dispose();
    }
    final three.BufferGeometry merged = three.BufferGeometry();
    merged.setAttribute(three.Attribute.position, three.Float32BufferAttribute(positions, 3));
    merged.setAttribute(three.Attribute.normal, three.Float32BufferAttribute(normals, 3));
    merged.setIndex(three.Uint32BufferAttribute(indices, 1));
    merged.computeBoundingSphere();
    _geometries.add(merged);
    final three.Mesh first = meshes.first;
    final three.Mesh batch = three.Mesh(merged, first.material);
    batch.castShadow = first.castShadow;
    batch.receiveShadow = first.receiveShadow;
    batch.matrixAutoUpdate = false;
    batch.updateMatrix();
    return batch;
  }

  void setVisible({
    required three.Group batched,
    required three.Material material,
    required bool visible,
  }) {
    for (final three.Object3D child in batched.children) {
      if (child is three.Mesh && child.material == material) {
        child.visible = visible;
      }
    }
  }

  void dispose() {
    for (final three.BufferGeometry geometry in _geometries) {
      geometry.dispose();
    }
    _geometries.clear();
    _sourceCount = 0;
  }
}
