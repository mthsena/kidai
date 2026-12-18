class MoodEmojiModel {
  final String base;
  final List<String> tones;

  const MoodEmojiModel({
    required this.base,
    required this.tones,
  });

  bool get hasTones {
    return tones.isNotEmpty;
  }

  String withTone({
    required int tone,
  }) {
    if (!hasTones || tone <= 0 || tone > tones.length) {
      return base;
    }
    return tones[tone - 1];
  }
}
