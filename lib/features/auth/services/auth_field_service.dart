import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';
import 'auth_nickname_service.dart';

class AuthFieldService {
  final AuthNicknameService nicknameService;

  AuthFieldService({
    required this.nicknameService,
  });

  String nicknameError({
    required String nickname,
  }) {
    return nicknameService.validate(nickname: nickname.trim());
  }

  String emailError({
    required String email,
  }) {
    final String trimmed = email.trim();
    if (trimmed.length > AuthConfig.emailMaxLength || !RegExp(AuthConfig.emailPattern).hasMatch(trimmed)) {
      return AuthTextsConfig.emailFormat;
    }
    return '';
  }

  String passwordError({
    required String password,
  }) {
    if (password.length < AuthConfig.passwordMinLength || password.length > AuthConfig.passwordMaxLength) {
      return AuthTextsConfig.passwordLength;
    }
    return '';
  }

  String codeError({
    required String code,
  }) {
    if (!RegExp(AuthConfig.codePattern).hasMatch(code.trim())) {
      return AuthTextsConfig.codeFormat;
    }
    return '';
  }

  String keyOf({
    required String email,
  }) {
    return email.trim().toLowerCase();
  }
}
