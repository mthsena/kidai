import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/game/mood/models/mood_category_model.dart';
import 'package:skooland/game/mood/models/mood_emoji_model.dart';

void main() {
  final List<MoodEmojiModel> all = [
    for (final MoodCategory category in MoodCategory.values) ...category.emojis,
  ];
  final Set<String> values = {
    for (final MoodEmojiModel emoji in all) ...[emoji.base, ...emoji.tones],
  };

  test('segue as categorias do teclado, todas com emojis', () {
    for (final MoodCategory category in MoodCategory.values) {
      expect(category.emojis, isNotEmpty);
    }
    expect(MoodCategory.smileys.emojis.first.base, '😀');
    expect(
      MoodCategory.flags.emojis.map((MoodEmojiModel emoji) {
        return emoji.base;
      }),
      contains('🇧🇷'),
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
    final MoodEmojiModel wave = MoodCategory.smileys.emojis.firstWhere((MoodEmojiModel emoji) {
      return emoji.base == '👋';
    });
    expect(wave.tones, ['👋🏻', '👋🏼', '👋🏽', '👋🏾', '👋🏿']);
    expect(wave.withTone(tone: 0), '👋');
    expect(wave.withTone(tone: 3), '👋🏽');
    expect(MoodCategory.smileys.emojis.first.withTone(tone: 3), '😀');
  });
}
