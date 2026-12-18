import '../../../game/character/models/character_sex_model.dart';
import '../../../game/character/models/character_skin_model.dart';

class AuthAccountModel {
  final String email;
  final CharacterSex sex;
  final String nickname;
  final CharacterSkin skin;
  final DateTime vipUntil;
  final bool vipRenews;
  final DateTime nicknameChangedAt;
  final String mood;
  final int moodTone;

  const AuthAccountModel({
    required this.email,
    required this.sex,
    required this.nickname,
    required this.skin,
    required this.vipUntil,
    required this.vipRenews,
    required this.nicknameChangedAt,
    required this.mood,
    required this.moodTone,
  });

  factory AuthAccountModel.created({
    required String email,
    required CharacterSex sex,
    required String nickname,
    required CharacterSkin skin,
  }) {
    return AuthAccountModel(
      email: email,
      sex: sex,
      nickname: nickname,
      skin: skin,
      vipUntil: never(),
      vipRenews: false,
      nicknameChangedAt: never(),
      mood: '',
      moodTone: 0,
    );
  }

  factory AuthAccountModel.empty() {
    return AuthAccountModel.created(email: '', sex: CharacterSex.boy, nickname: '', skin: CharacterSkin.boy01);
  }

  factory AuthAccountModel.fromMap(Map<String, dynamic> map) {
    return AuthAccountModel(
      email: map['email'] as String? ?? '',
      sex: CharacterSex.fromName(name: map['sex'] as String? ?? ''),
      nickname: map['nickname'] as String? ?? '',
      skin: CharacterSkin.fromId(skinId: map['skin'] as String? ?? ''),
      vipUntil: DateTime.fromMillisecondsSinceEpoch(map['vipUntil'] as int? ?? 0),
      vipRenews: map['vipRenews'] as bool? ?? false,
      nicknameChangedAt: DateTime.fromMillisecondsSinceEpoch(map['nicknameChangedAt'] as int? ?? 0),
      mood: map['mood'] as String? ?? '',
      moodTone: map['moodTone'] as int? ?? 0,
    );
  }

  static DateTime never() {
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'sex': sex.name,
      'nickname': nickname,
      'skin': skin.skinId,
      'vipUntil': vipUntil.millisecondsSinceEpoch,
      'vipRenews': vipRenews,
      'nicknameChangedAt': nicknameChangedAt.millisecondsSinceEpoch,
      'mood': mood,
      'moodTone': moodTone,
    };
  }

  AuthAccountModel withSkin({
    required CharacterSkin skin,
  }) {
    return AuthAccountModel(
      email: email,
      sex: sex,
      nickname: nickname,
      skin: skin,
      vipUntil: vipUntil,
      vipRenews: vipRenews,
      nicknameChangedAt: nicknameChangedAt,
      mood: mood,
      moodTone: moodTone,
    );
  }

  AuthAccountModel withVip({
    required DateTime vipUntil,
    required bool vipRenews,
  }) {
    return AuthAccountModel(
      email: email,
      sex: sex,
      nickname: nickname,
      skin: skin,
      vipUntil: vipUntil,
      vipRenews: vipRenews,
      nicknameChangedAt: nicknameChangedAt,
      mood: mood,
      moodTone: moodTone,
    );
  }

  AuthAccountModel withNickname({
    required String nickname,
    required DateTime changedAt,
  }) {
    return AuthAccountModel(
      email: email,
      sex: sex,
      nickname: nickname,
      skin: skin,
      vipUntil: vipUntil,
      vipRenews: vipRenews,
      nicknameChangedAt: changedAt,
      mood: mood,
      moodTone: moodTone,
    );
  }

  AuthAccountModel withMood({
    required String mood,
    required int moodTone,
  }) {
    return AuthAccountModel(
      email: email,
      sex: sex,
      nickname: nickname,
      skin: skin,
      vipUntil: vipUntil,
      vipRenews: vipRenews,
      nicknameChangedAt: nicknameChangedAt,
      mood: mood,
      moodTone: moodTone,
    );
  }

  bool get isEmpty {
    return email.isEmpty;
  }
}
