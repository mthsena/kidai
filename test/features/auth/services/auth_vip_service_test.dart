import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/features/auth/models/auth_account_model.dart';
import 'package:skooland/features/auth/services/auth_vip_service.dart';
import 'package:skooland/game/character/models/character_sex_model.dart';
import 'package:skooland/game/character/models/character_skin_model.dart';

void main() {
  final AuthVipService service = AuthVipService();
  final AuthAccountModel account = AuthAccountModel.created(
    email: 'a@b.com',
    sex: CharacterSex.boy,
    nickname: 'Lobo',
    skin: CharacterSkin.boy01,
  );

  test('soma meses respeitando o último dia do mês', () {
    expect(service.addMonths(date: DateTime(2026, 1, 31), months: 1), DateTime(2026, 2, 28));
    expect(service.addMonths(date: DateTime(2026, 11, 30), months: 3), DateTime(2027, 2, 28));
    expect(service.addMonths(date: DateTime(2026, 5, 15), months: 3), DateTime(2026, 8, 15));
  });

  test('conta nova não é VIP e pode usar só skins grátis do próprio sexo', () {
    final DateTime now = DateTime(2026, 6);
    expect(service.isActive(account: account, now: now), isFalse);
    expect(service.canUse(account: account, skin: CharacterSkin.boy02, now: now), isTrue);
    expect(service.canUse(account: account, skin: CharacterSkin.girl02, now: now), isFalse);
    expect(service.canChangeNickname(account: account, now: now), isFalse);
  });

  test('reativar a renovação de um VIP ainda válido não muda o fim do período', () {
    final DateTime now = DateTime(2026, 6);
    final AuthAccountModel active = service.activate(account: account, now: now);
    final AuthAccountModel canceled = service.cancel(account: active);
    final AuthAccountModel renewed = service.activate(account: canceled, now: DateTime(2026, 6, 10));
    expect(renewed.vipUntil, active.vipUntil);
    expect(renewed.vipRenews, isTrue);
  });

  test('a primeira troca de apelido com VIP é liberada na hora', () {
    final DateTime now = DateTime(2026, 6);
    final AuthAccountModel active = service.activate(account: account, now: now);
    expect(service.canChangeNickname(account: active, now: now), isTrue);
  });

  test('todo sexo tem uma skin grátis para voltar quando o VIP acaba', () {
    for (final CharacterSex sex in CharacterSex.values) {
      expect(CharacterSkin.firstFree(sex: sex).vip, isFalse);
    }
  });

  test('conta os dias que faltam para renovar, arredondando para cima', () {
    final AuthAccountModel active = service.activate(account: account, now: DateTime(2026, 6, 1, 12));
    expect(service.daysLeft(account: active, now: DateTime(2026, 6, 1, 12)), 30);
    expect(service.daysLeft(account: active, now: DateTime(2026, 6, 30, 13)), 1);
    expect(service.daysLeft(account: account, now: DateTime(2026, 6)), 0);
  });
}
