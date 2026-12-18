import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/features/auth/configs/auth_texts_config.dart';
import 'package:skooland/features/auth/services/auth_nickname_service.dart';

void main() {
  final AuthNicknameService service = AuthNicknameService();

  test('aceita de 3 a 16 letras sem acento e underscore', () {
    for (final String nickname in ['Ana', 'Raposa_Azul', 'abcdefghijklmnop', '_leo_']) {
      expect(service.validate(nickname: nickname), isEmpty, reason: nickname);
    }
  });

  test('recusa tamanho fora de 3 a 16', () {
    expect(service.validate(nickname: 'Al'), AuthTextsConfig.nicknameLength);
    expect(service.validate(nickname: 'abcdefghijklmnopq'), AuthTextsConfig.nicknameLength);
  });

  test('recusa números, espaços, acentos e símbolos', () {
    for (final String nickname in ['Ana1', 'Ana Luz', 'João', 'ana-luz', 'ana.luz']) {
      expect(service.validate(nickname: nickname), AuthTextsConfig.nicknameCharacters, reason: nickname);
    }
  });

  test('recusa palavrões, inclusive com maiúsculas e underscore', () {
    for (final String nickname in ['Merda', 'super_PORRA', 'boy_caralho', 'xxmerda', 'fuck_you']) {
      expect(service.validate(nickname: nickname), AuthTextsConfig.nicknameBlocked, reason: nickname);
    }
  });

  test('não bloqueia palavras comuns que só contêm o termo no meio', () {
    expect(service.validate(nickname: 'Computador'), isEmpty);
  });
}
