import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/features/auth/models/auth_account_model.dart';

void main() {
  test('lê a lista de humores e converte o humor único antigo', () {
    expect(
      AuthAccountModel.moodsFromMap(
        map: {
          'moods': ['😀', '😎'],
        },
      ),
      ['😀', '😎'],
    );
    expect(AuthAccountModel.moodsFromMap(map: {'mood': '🐶'}), ['🐶']);
    expect(AuthAccountModel.moodsFromMap(map: {'mood': ''}), isEmpty);
    expect(
      AuthAccountModel.created(
        email: 'a@b.c',
        sex: AuthAccountModel.empty().sex,
        nickname: 'Ana',
        skin: AuthAccountModel.empty().skin,
      ).toMap()['moods'],
      isEmpty,
    );
  });
}
