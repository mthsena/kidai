import '../../../game/character/models/character_sex_model.dart';
import '../../../game/character/models/character_skin_model.dart';

class AuthAccountModel {
  final String email;
  final CharacterSex sex;
  final String nickname;
  final CharacterSkin skin;

  const AuthAccountModel({
    required this.email,
    required this.sex,
    required this.nickname,
    required this.skin,
  });

  factory AuthAccountModel.empty() {
    return const AuthAccountModel(email: '', sex: CharacterSex.boy, nickname: '', skin: CharacterSkin.boy01);
  }

  factory AuthAccountModel.fromMap(Map<String, dynamic> map) {
    return AuthAccountModel(
      email: map['email'] as String? ?? '',
      sex: CharacterSex.fromName(name: map['sex'] as String? ?? ''),
      nickname: map['nickname'] as String? ?? '',
      skin: CharacterSkin.fromId(skinId: map['skin'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'sex': sex.name,
      'nickname': nickname,
      'skin': skin.skinId,
    };
  }

  AuthAccountModel copyWith({
    required CharacterSkin skin,
  }) {
    return AuthAccountModel(email: email, sex: sex, nickname: nickname, skin: skin);
  }

  bool get isEmpty {
    return email.isEmpty;
  }
}
