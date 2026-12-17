import 'dart:typed_data';

class RenderToonGradientService {
  static const int channelsPerTexel = 4;
  static const int opaqueAlpha = 255;

  Uint8List buildTexels({
    required List<int> steps,
  }) {
    final Uint8List texels = Uint8List(steps.length * channelsPerTexel);
    for (int index = 0; index < steps.length; index++) {
      final int offset = index * channelsPerTexel;
      texels[offset] = steps[index];
      texels[offset + 1] = steps[index];
      texels[offset + 2] = steps[index];
      texels[offset + 3] = opaqueAlpha;
    }
    return texels;
  }
}
