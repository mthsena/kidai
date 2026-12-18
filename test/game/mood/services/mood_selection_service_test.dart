import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/mood/configs/mood_config.dart';
import 'package:skooland/game/mood/services/mood_selection_service.dart';

void main() {
  final MoodSelectionService service = MoodSelectionService();

  test('sem VIP, o humor é um emoji só e escolher outro troca', () {
    expect(service.add(moods: ['😀'], mood: '😎', limit: MoodConfig.freeMoods), ['😎']);
  });

  test('com VIP, guarda dois na ordem escolhida e o mais antigo sai', () {
    List<String> moods = service.add(moods: [], mood: '😀', limit: MoodConfig.vipMoods);
    moods = service.add(moods: moods, mood: '😎', limit: MoodConfig.vipMoods);
    expect(moods, ['😀', '😎']);
    moods = service.add(moods: moods, mood: '🐶', limit: MoodConfig.vipMoods);
    expect(moods, ['😎', '🐶']);
    expect(service.add(moods: moods, mood: '🐶', limit: MoodConfig.vipMoods), ['😎', '🐶']);
  });

  test('quando o VIP acaba, fica só o mais recente', () {
    expect(service.limited(moods: ['😀', '😎'], limit: MoodConfig.freeMoods), ['😎']);
  });
}
