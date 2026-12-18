import 'dart:math' as math;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/clock/services/clock_service.dart';
import 'package:skooland/core/log/services/log_service.dart';
import 'package:skooland/core/notifier/failures/notifier_failure.dart';
import 'package:skooland/features/auth/configs/auth_config.dart';
import 'package:skooland/features/auth/configs/auth_texts_config.dart';
import 'package:skooland/features/auth/models/auth_account_model.dart';
import 'package:skooland/features/auth/models/auth_document_model.dart';
import 'package:skooland/features/auth/models/auth_pending_model.dart';
import 'package:skooland/features/auth/models/auth_test_account_model.dart';
import 'package:skooland/features/auth/repositories/auth_account_repository.dart';
import 'package:skooland/features/auth/services/auth_field_service.dart';
import 'package:skooland/features/auth/services/auth_nickname_service.dart';
import 'package:skooland/features/auth/services/auth_password_service.dart';
import 'package:skooland/features/auth/services/auth_storage_service.dart';
import 'package:skooland/features/auth/services/auth_vip_service.dart';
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

class FakeClockService extends ClockService {
  DateTime current = DateTime(2026, 1, 31, 10);

  @override
  DateTime now() {
    return current;
  }
}

AuthAccountRepository buildRepository({
  required FlutterSecureStorage storage,
  required ClockService clock,
}) {
  return AuthAccountRepository(
    logService: LogService(),
    fieldService: AuthFieldService(nicknameService: AuthNicknameService()),
    passwordService: AuthPasswordService(random: math.Random(3)),
    storageService: AuthStorageService(storage: storage, logService: LogService()),
    vipService: AuthVipService(),
    clockService: clock,
    random: math.Random(7),
    testAccounts: [
      AuthTestAccountModel(
        account: AuthAccountModel.created(
          email: AuthConfig.testGirlEmail,
          sex: CharacterSex.girl,
          nickname: AuthConfig.testGirlNickname,
          skin: CharacterSkin.girl02,
        ),
        password: AuthConfig.testGirlPassword,
      ),
    ],
  );
}

void main() {
  late FlutterSecureStorage storage;
  late FakeClockService clock;
  late AuthAccountRepository repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    storage = const FlutterSecureStorage();
    clock = FakeClockService();
    repository = buildRepository(storage: storage, clock: clock);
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

  test('não gera código sem aceitar os dois documentos', () async {
    for (final AuthDocument document in AuthDocument.values) {
      await expectLater(
        repository.signUp(
          accepted: {document},
          nickname: 'Raposa',
          email: 'raposa@exemplo.com',
          password: 'segredo',
          sex: CharacterSex.boy,
        ),
        failsWith(AuthTextsConfig.documentsRequired),
      );
    }
  });

  test('o cadastro só existe depois de confirmar o código enviado ao e-mail', () async {
    final AuthPendingModel pending = await repository.signUp(
      accepted: AuthDocument.values.toSet(),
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
      accepted: AuthDocument.values.toSet(),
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
        accepted: AuthDocument.values.toSet(),
        nickname: 'Outra',
        email: AuthConfig.testGirlEmail,
        password: 'segredo',
        sex: CharacterSex.girl,
      ),
      failsWith(AuthTextsConfig.emailTaken),
    );
    expect(
      repository.signUp(
        accepted: AuthDocument.values.toSet(),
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
      repository.signUp(
        accepted: AuthDocument.values.toSet(),
        nickname: 'ab',
        email: 'a@b.com',
        password: 'segredo',
        sex: CharacterSex.boy,
      ),
      failsWith(AuthTextsConfig.nicknameLength),
    );
    expect(
      repository.signUp(
        accepted: AuthDocument.values.toSet(),
        nickname: 'Valido',
        email: 'sem-arroba',
        password: 'segredo',
        sex: CharacterSex.boy,
      ),
      failsWith(AuthTextsConfig.emailFormat),
    );
    expect(
      repository.signUp(
        accepted: AuthDocument.values.toSet(),
        nickname: 'Valido',
        email: 'a@b.com',
        password: '123',
        sex: CharacterSex.boy,
      ),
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

  test('guarda a conta confirmada, a última skin e o humor, e restaura ao reabrir o app', () async {
    final AuthPendingModel pending = await repository.signUp(
      accepted: AuthDocument.values.toSet(),
      nickname: 'Raposa_Azul',
      email: 'raposa@exemplo.com',
      password: 'segredo',
      sex: CharacterSex.boy,
    );
    await repository.confirm(email: 'raposa@exemplo.com', code: pending.code);
    await repository.saveSkin(email: 'raposa@exemplo.com', skin: CharacterSkin.boy03);
    await repository.saveMood(email: 'raposa@exemplo.com', moods: ['👋🏽', '😎'], moodTone: 3);
    final AuthAccountRepository reopened = buildRepository(storage: storage, clock: clock);
    final AuthAccountModel account = await reopened.signIn(email: 'raposa@exemplo.com', password: 'segredo');
    expect(account.nickname, 'Raposa_Azul');
    expect(account.skin, CharacterSkin.boy03);
    expect(account.moods, ['👋🏽', '😎']);
    expect(account.moodTone, 3);
    final AuthAccountModel cleared = await reopened.saveMood(email: 'raposa@exemplo.com', moods: [], moodTone: 3);
    expect(cleared.moods, isEmpty);
    await expectLater(
      reopened.signUp(
        accepted: AuthDocument.values.toSet(),
        nickname: 'raposa_azul',
        email: 'outro@exemplo.com',
        password: 'segredo',
        sex: CharacterSex.boy,
      ),
      failsWith(AuthTextsConfig.nicknameTaken),
    );
  });

  test('nunca guarda a senha em texto nem cadastros sem confirmação', () async {
    await repository.signUp(
      accepted: AuthDocument.values.toSet(),
      nickname: 'Pendente',
      email: 'pendente@exemplo.com',
      password: 'segredo',
      sex: CharacterSex.girl,
    );
    final AuthPendingModel pending = await repository.signUp(
      accepted: AuthDocument.values.toSet(),
      nickname: 'Confirmada',
      email: 'confirmada@exemplo.com',
      password: 'senha_unica_123',
      sex: CharacterSex.girl,
    );
    await repository.confirm(email: 'confirmada@exemplo.com', code: pending.code);
    final String raw = await storage.read(key: AuthConfig.storageAccountsKey) ?? '';
    expect(raw, contains('confirmada@exemplo.com'));
    expect(raw, isNot(contains('senha_unica_123')));
    expect(raw, isNot(contains('pendente@exemplo.com')));
  });

  test('ignora dados guardados corrompidos sem travar o login', () async {
    FlutterSecureStorage.setMockInitialValues({AuthConfig.storageAccountsKey: 'isso nao e json'});
    final AuthAccountRepository broken = buildRepository(storage: const FlutterSecureStorage(), clock: clock);
    final AuthAccountModel account = await broken.signIn(
      email: AuthConfig.testGirlEmail,
      password: AuthConfig.testGirlPassword,
    );
    expect(account.nickname, AuthConfig.testGirlNickname);
  });

  test('VIP de teste vale um mês, renova sozinho e, cancelado, vale até o fim do mês pago', () async {
    final AuthAccountModel active = await repository.activateVip(email: AuthConfig.testGirlEmail);
    expect(active.vipUntil, DateTime(2026, 2, 28, 10));
    expect(active.vipRenews, isTrue);
    clock.current = DateTime(2026, 3, 5);
    final AuthAccountModel renewed = await repository.signIn(
      email: AuthConfig.testGirlEmail,
      password: AuthConfig.testGirlPassword,
    );
    expect(renewed.vipUntil, DateTime(2026, 3, 28, 10));
    final AuthAccountModel canceled = await repository.cancelVip(email: AuthConfig.testGirlEmail);
    expect(canceled.vipRenews, isFalse);
    expect(canceled.vipUntil, DateTime(2026, 3, 28, 10));
    clock.current = DateTime(2026, 3, 29);
    await expectLater(
      repository.changeNickname(email: AuthConfig.testGirlEmail, nickname: 'Estrela'),
      failsWith(AuthTextsConfig.vipRequired),
    );
  });

  test('troca de apelido só com VIP, libera o antigo e bloqueia a próxima por 3 meses', () async {
    await expectLater(
      repository.changeNickname(email: AuthConfig.testGirlEmail, nickname: 'Estrela'),
      failsWith(AuthTextsConfig.vipRequired),
    );
    await repository.activateVip(email: AuthConfig.testGirlEmail);
    await expectLater(
      repository.changeNickname(email: AuthConfig.testGirlEmail, nickname: AuthConfig.testGirlNickname),
      failsWith(AuthTextsConfig.nicknameSame),
    );
    await expectLater(
      repository.changeNickname(email: AuthConfig.testGirlEmail, nickname: 'Ana1'),
      failsWith(AuthTextsConfig.nicknameCharacters),
    );
    final AuthAccountModel changed = await repository.changeNickname(
      email: AuthConfig.testGirlEmail,
      nickname: 'Estrela',
    );
    expect(changed.nickname, 'Estrela');
    clock.current = DateTime(2026, 4, 30);
    await expectLater(
      repository.changeNickname(email: AuthConfig.testGirlEmail, nickname: 'Cometa'),
      failsWith(AuthTextsConfig.nicknameCooldown),
    );
    final AuthPendingModel pending = await repository.signUp(
      accepted: AuthDocument.values.toSet(),
      nickname: AuthConfig.testGirlNickname,
      email: 'nova@exemplo.com',
      password: 'segredo',
      sex: CharacterSex.girl,
    );
    expect(pending.email, 'nova@exemplo.com');
    clock.current = DateTime(2026, 5);
    final AuthAccountModel again = await repository.changeNickname(email: AuthConfig.testGirlEmail, nickname: 'Cometa');
    expect(again.nickname, 'Cometa');
  });
}
