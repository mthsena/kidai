import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';

class AuthNicknameService {
  String validate({
    required String nickname,
  }) {
    if (nickname.length < AuthConfig.nicknameMinLength || nickname.length > AuthConfig.nicknameMaxLength) {
      return AuthTextsConfig.nicknameLength;
    }
    if (!RegExp(AuthConfig.nicknamePattern).hasMatch(nickname)) {
      return AuthTextsConfig.nicknameCharacters;
    }
    if (isBlocked(nickname: nickname)) {
      return AuthTextsConfig.nicknameBlocked;
    }
    return '';
  }

  bool isBlocked({
    required String nickname,
  }) {
    final String lower = nickname.toLowerCase();
    final String compact = lower.replaceAll(AuthConfig.nicknameSeparator, '');
    final List<String> tokens = lower.split(AuthConfig.nicknameSeparator);
    for (final String term in AuthConfig.blockedTerms) {
      if (compact.startsWith(term) || compact.endsWith(term)) {
        return true;
      }
      for (final String token in tokens) {
        if (token.startsWith(term)) {
          return true;
        }
      }
    }
    return false;
  }

  String keyOf({
    required String nickname,
  }) {
    return nickname.trim().toLowerCase();
  }
}
