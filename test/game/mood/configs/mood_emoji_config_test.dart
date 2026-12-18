import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/mood/configs/mood_emoji_config.dart';
import 'package:skooland/game/mood/models/mood_emoji_model.dart';

void main() {
  const List<MoodEmojiModel> all = MoodEmojiConfig.all;
  final Set<String> values = {
    for (final MoodEmojiModel emoji in all) ...[emoji.base, ...emoji.tones],
  };

  test('é uma lista só e curta, sem bandeiras nem símbolos, e nenhum emoji repetido', () {
    expect(all.length, lessThanOrEqualTo(128));
    expect(all.first.base, '😀');
    expect(values, isNot(contains('🇧🇷')));
    expect(values, isNot(contains('☮️')));
    expect(
      all
          .map((MoodEmojiModel emoji) {
            return emoji.base;
          })
          .toSet()
          .length,
      all.length,
    );
  });

  test('deixa de fora os emojis impróprios para 9 a 15 anos', () {
    for (final String blocked in [
      '🖕',
      '🖕🏽',
      '🤬',
      '🍺',
      '🍷',
      '🚬',
      '💊',
      '💉',
      '🩸',
      '🔪',
      '🗡️',
      '💣',
      '🔫',
      '⚰️',
      '🪦',
      '🎰',
      '🔞',
      '🍆',
      '🍑',
      '💦',
      '👅',
      '🫦',
      '💋',
      '💏',
      '👙',
    ]) {
      expect(values, isNot(contains(blocked)), reason: blocked);
    }
  });

  test('emojis com tons trazem as cinco variações na ordem do teclado', () {
    final MoodEmojiModel wave = all.firstWhere((MoodEmojiModel emoji) {
      return emoji.base == '👋';
    });
    expect(wave.tones, ['👋🏻', '👋🏼', '👋🏽', '👋🏾', '👋🏿']);
    expect(wave.withTone(tone: 0), '👋');
    expect(wave.withTone(tone: 3), '👋🏽');
    expect(all.first.withTone(tone: 3), '😀');
  });
}
