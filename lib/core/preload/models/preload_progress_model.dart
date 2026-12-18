final class PreloadProgressModel {
  final double value;
  final String step;

  const PreloadProgressModel({
    required this.value,
    required this.step,
  });

  bool get isComplete {
    return value >= 1;
  }
}
