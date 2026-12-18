import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/log/services/log_service.dart';
import 'package:skooland/core/notifier/failures/notifier_failure.dart';
import 'package:skooland/features/auth/configs/auth_config.dart';
import 'package:skooland/features/auth/configs/auth_texts_config.dart';
import 'package:skooland/features/auth/models/auth_account_model.dart';
import 'package:skooland/features/auth/models/auth_pending_model.dart';
import 'package:skooland/features/auth/models/auth_test_account_model.dart';
import 'package:skooland/features/auth/repositories/auth_account_repository.dart';
import 'package:skooland/features/auth/services/auth_field_service.dart';
import 'package:skooland/features/auth/services/auth_nickname_service.dart';
import 'package:skooland/game/character/models/character_sex_model.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';

Matcher failsWith(String message) {
  return throwsA(
    isA<NotifierFailure>().having(
      (NotifierFailure failure) {
        return failure.message;
      },
      'message',
      message,
    ),
  );
}

void main() {
  late AuthAccountRepository repository;

  setUp(() {
    repository = AuthAccountRepository(
      logService: LogService(),
      fieldService: AuthFieldService(nicknameService: AuthNicknameService()),
      random: math.Random(7),
      testAccounts: const [
        AuthTestAccountModel(
          account: AuthAccountModel(
            email: AuthConfig.testGirlEmail,
            sex: CharacterSex.girl,
            nickname: AuthConfig.testGirlNickname,
            skin: CharacterSkin.girl01,
          ),
          password: AuthConfig.testGirlPassword,
        ),
      ],
    );
  });

  test('entra com a conta de teste usando e-mail e senha, sem diferenciar maiúsculas no e-mail', () async {
    final AuthAccountModel account = await repository.signIn(
      email: AuthConfig.testGirlEmail.toUpperCase(),
      password: AuthConfig.testGirlPassword,
    );
    expect(account.nickname, AuthConfig.testGirlNickname);
    expect(account.sex, CharacterSex.girl);
  });

  test('recusa senha errada', () {
    expect(
      repository.signIn(email: AuthConfig.testGirlEmail, password: 'errada'),
      failsWith(AuthTextsConfig.invalidCredentials),
    );
  });

  test('o cadastro só existe depois de confirmar o código enviado ao e-mail', () async {
    final AuthPendingModel pending = await repository.signUp(
      nickname: 'Raposa_Azul',
      email: 'raposa@exemplo.com',
      password: 'segredo',
      sex: CharacterSex.boy,
    );
    expect(pending.code, matches(AuthConfig.codePattern));
    await expectLater(
      repository.signIn(email: 'raposa@exemplo.com', password: 'segredo'),
      failsWith(AuthTextsConfig.invalidCredentials),
    );
    final AuthAccountModel account = await repository.confirm(email: 'raposa@exemplo.com', code: pending.code);
    expect(account.nickname, 'Raposa_Azul');
    expect(account.skin, CharacterSkin.ofSex(sex: CharacterSex.boy).first);
    final AuthAccountModel signedIn = await repository.signIn(email: 'raposa@exemplo.com', password: 'segredo');
    expect(signedIn.nickname, 'Raposa_Azul');
  });

  test('recusa código errado e aceita o novo código reenviado', () async {
    final AuthPendingModel first = await repository.signUp(
      nickname: 'Lobo',
      email: 'lobo@exemplo.com',
      password: 'segredo',
      sex: CharacterSex.boy,
    );
    final String wrong = first.code == '000000' ? '111111' : '000000';
    await expectLater(
      repository.confirm(email: 'lobo@exemplo.com', code: wrong),
      failsWith(AuthTextsConfig.codeWrong),
    );
    final AuthPendingModel resent = await repository.resendCode(email: 'lobo@exemplo.com');
    final AuthAccountModel account = await repository.confirm(email: 'lobo@exemplo.com', code: resent.code);
    expect(account.email, 'lobo@exemplo.com');
  });

  test('recusa e-mail e apelido já usados', () {
    expect(
      repository.signUp(
        nickname: 'Outra',
        email: AuthConfig.testGirlEmail,
        password: 'segredo',
        sex: CharacterSex.girl,
      ),
      failsWith(AuthTextsConfig.emailTaken),
    );
    expect(
      repository.signUp(
        nickname: AuthConfig.testGirlNickname.toLowerCase(),
        email: 'nova@exemplo.com',
        password: 'segredo',
        sex: CharacterSex.girl,
      ),
      failsWith(AuthTextsConfig.nicknameTaken),
    );
  });

  test('recusa campos inválidos', () {
    expect(
      repository.signUp(nickname: 'ab', email: 'a@b.com', password: 'segredo', sex: CharacterSex.boy),
      failsWith(AuthTextsConfig.nicknameLength),
    );
    expect(
      repository.signUp(nickname: 'Valido', email: 'sem-arroba', password: 'segredo', sex: CharacterSex.boy),
      failsWith(AuthTextsConfig.emailFormat),
    );
    expect(
      repository.signUp(nickname: 'Valido', email: 'a@b.com', password: '123', sex: CharacterSex.boy),
      failsWith(AuthTextsConfig.passwordLength),
    );
  });

  test('salva só skins do sexo da conta', () async {
    final AuthAccountModel updated = await repository.saveSkin(
      email: AuthConfig.testGirlEmail,
      skin: CharacterSkin.girl02,
    );
    expect(updated.skin, CharacterSkin.girl02);
    await expectLater(
      repository.saveSkin(email: AuthConfig.testGirlEmail, skin: CharacterSkin.boy01),
      failsWith(AuthTextsConfig.skinNotAllowed),
    );
  });
}
