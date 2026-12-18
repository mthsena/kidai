import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';

import '../configs/auth_config.dart';

class AuthPasswordService {
  final math.Random random;

  AuthPasswordService({
    required this.random,
  });

  String newSalt() {
    final List<int> bytes = List<int>.generate(AuthConfig.saltBytes, (int index) {
      return random.nextInt(256);
    });
    return base64Url.encode(bytes);
  }

  String hash({
    required String password,
    required String salt,
  }) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }

  bool matches({
    required String password,
    required String salt,
    required String hash,
  }) {
    return this.hash(password: password, salt: salt) == hash;
  }
}
