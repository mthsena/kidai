import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/features/auth/services/auth_password_service.dart';

void main() {
  final AuthPasswordService service = AuthPasswordService(random: math.Random(1));

  test('cada conta recebe um sal diferente', () {
    expect(service.newSalt(), isNot(service.newSalt()));
  });

  test('confere a senha pelo hash com sal, sem guardar a senha', () {
    final String salt = service.newSalt();
    final String hash = service.hash(password: 'segredo', salt: salt);
    expect(hash, isNot(contains('segredo')));
    expect(service.matches(password: 'segredo', salt: salt, hash: hash), isTrue);
    expect(service.matches(password: 'Segredo', salt: salt, hash: hash), isFalse);
    expect(service.hash(password: 'segredo', salt: service.newSalt()), isNot(hash));
  });
}
