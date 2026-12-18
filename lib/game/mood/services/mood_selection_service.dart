class MoodSelectionService {
  List<String> add({
    required List<String> moods,
    required String mood,
    required int limit,
  }) {
    if (moods.contains(mood)) {
      return limited(moods: moods, limit: limit);
    }
    return limited(moods: [...moods, mood], limit: limit);
  }

  List<String> limited({
    required List<String> moods,
    required int limit,
  }) {
    if (moods.length <= limit) {
      return moods;
    }
    return moods.sublist(moods.length - limit);
  }
}
