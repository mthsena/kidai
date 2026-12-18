import '../../../game/character/models/character_sex_model.dart';

class AuthSignUpModel {
  final String nickname;
  final String email;
  final String password;
  final CharacterSex sex;
  final String code;

  const AuthSignUpModel({
    required this.nickname,
    required this.email,
    required this.password,
    required this.sex,
    required this.code,
  });

  factory AuthSignUpModel.empty() {
    return const AuthSignUpModel(nickname: '', email: '', password: '', sex: CharacterSex.boy, code: '');
  }

  AuthSignUpModel copyWith({
    required String code,
  }) {
    return AuthSignUpModel(nickname: nickname, email: email, password: password, sex: sex, code: code);
  }

  bool get isEmpty {
    return email.isEmpty;
  }
}
