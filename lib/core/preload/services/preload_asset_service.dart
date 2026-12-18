import 'package:flutter/services.dart';

class PreloadAssetService {
  final Map<String, Uint8List> _cache = {};

  int get cachedCount {
    return _cache.length;
  }

  Future<void> preload({
    required List<String> paths,
    required void Function(int loaded, int total) onProgress,
  }) async {
    int loaded = 0;
    onProgress(loaded, paths.length);
    for (final String path in paths) {
      await load(path: path);
      loaded++;
      onProgress(loaded, paths.length);
    }
  }

  Future<Uint8List> load({
    required String path,
  }) async {
    if (!_cache.containsKey(path)) {
      final ByteData data = await rootBundle.load(path);
      _cache[path] = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    }
    return _cache[path] ?? Uint8List(0);
  }
}
