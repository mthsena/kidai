import 'auth_account_model.dart';

class AuthStoredAccountModel {
  final AuthAccountModel account;
  final String salt;
  final String hash;

  const AuthStoredAccountModel({
    required this.account,
    required this.salt,
    required this.hash,
  });

  factory AuthStoredAccountModel.empty() {
    return AuthStoredAccountModel(account: AuthAccountModel.empty(), salt: '', hash: '');
  }

  factory AuthStoredAccountModel.fromMap(Map<String, dynamic> map) {
    return AuthStoredAccountModel(
      account: AuthAccountModel.fromMap(map['account'] as Map<String, dynamic>? ?? {}),
      salt: map['salt'] as String? ?? '',
      hash: map['hash'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'account': account.toMap(),
      'salt': salt,
      'hash': hash,
    };
  }

  AuthStoredAccountModel copyWith({
    required AuthAccountModel account,
  }) {
    return AuthStoredAccountModel(account: account, salt: salt, hash: hash);
  }

  bool get isEmpty {
    return account.isEmpty || salt.isEmpty || hash.isEmpty;
  }
}
