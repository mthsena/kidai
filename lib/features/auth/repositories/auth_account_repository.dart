import 'dart:math' as math;

import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../game/character/models/character_sex_model.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';
import '../models/auth_account_model.dart';
import '../models/auth_pending_model.dart';
import '../models/auth_signup_model.dart';
import '../models/auth_test_account_model.dart';
import '../services/auth_field_service.dart';

class AuthAccountRepository {
  final LogService logService;
  final AuthFieldService fieldService;
  final math.Random random;
  final Map<String, AuthAccountModel> _accounts = {};
  final Map<String, String> _passwords = {};
  final Map<String, AuthSignUpModel> _pending = {};
  final Set<String> _nicknames = {};

  AuthAccountRepository({
    required this.logService,
    required this.fieldService,
    required this.random,
    required List<AuthTestAccountModel> testAccounts,
  }) {
    for (final AuthTestAccountModel test in testAccounts) {
      _store(account: test.account, password: test.password);
    }
  }

  Future<AuthAccountModel> signIn({
    required String email,
    required String password,
  }) async {
    final String key = fieldService.keyOf(email: email);
    final AuthAccountModel account = _accounts[key] ?? AuthAccountModel.empty();
    if (account.isEmpty || _passwords[key] != password) {
      logService.send('auth_sign_in_failed reason=invalid_credentials');
      throw const NotifierFailure(AuthTextsConfig.invalidCredentials);
    }
    logService.send('auth_sign_in_succeeded sex=${account.sex.name}');
    return account;
  }

  Future<AuthPendingModel> signUp({
    required String nickname,
    required String email,
    required String password,
    required CharacterSex sex,
  }) async {
    final String trimmedNickname = nickname.trim();
    final String trimmedEmail = email.trim();
    final String error = validate(nickname: trimmedNickname, email: trimmedEmail, password: password);
    if (error.isNotEmpty) {
      logService.send('auth_sign_up_failed reason=invalid_fields');
      throw NotifierFailure(error);
    }
    final AuthSignUpModel pending = AuthSignUpModel(
      nickname: trimmedNickname,
      email: trimmedEmail,
      password: password,
      sex: sex,
      code: _newCode(),
    );
    _pending[fieldService.keyOf(email: trimmedEmail)] = pending;
    logService.send('auth_sign_up_code_sent sex=${sex.name}');
    return AuthPendingModel(email: pending.email, code: pending.code);
  }

  Future<AuthPendingModel> resendCode({
    required String email,
  }) async {
    final String key = fieldService.keyOf(email: email);
    final AuthSignUpModel pending = _pending[key] ?? AuthSignUpModel.empty();
    if (pending.isEmpty) {
      logService.send('auth_code_resend_failed reason=pending_missing');
      throw const NotifierFailure(AuthTextsConfig.signUpMissing);
    }
    final AuthSignUpModel renewed = pending.copyWith(code: _newCode());
    _pending[key] = renewed;
    logService.send('auth_code_resent');
    return AuthPendingModel(email: renewed.email, code: renewed.code);
  }

  Future<AuthAccountModel> confirm({
    required String email,
    required String code,
  }) async {
    final String key = fieldService.keyOf(email: email);
    final AuthSignUpModel pending = _pending[key] ?? AuthSignUpModel.empty();
    if (pending.isEmpty) {
      logService.send('auth_confirm_failed reason=pending_missing');
      throw const NotifierFailure(AuthTextsConfig.signUpMissing);
    }
    if (pending.code != code.trim()) {
      logService.send('auth_confirm_failed reason=wrong_code');
      throw const NotifierFailure(AuthTextsConfig.codeWrong);
    }
    final String error = _uniqueness(nickname: pending.nickname, email: pending.email);
    if (error.isNotEmpty) {
      _pending.remove(key);
      logService.send('auth_confirm_failed reason=taken');
      throw NotifierFailure(error);
    }
    final AuthAccountModel account = AuthAccountModel(
      email: pending.email,
      sex: pending.sex,
      nickname: pending.nickname,
      skin: CharacterSkin.ofSex(sex: pending.sex).first,
    );
    _store(account: account, password: pending.password);
    _pending.remove(key);
    logService.send('auth_sign_up_succeeded sex=${account.sex.name}');
    return account;
  }

  Future<AuthAccountModel> saveSkin({
    required String email,
    required CharacterSkin skin,
  }) async {
    final String key = fieldService.keyOf(email: email);
    final AuthAccountModel account = _accounts[key] ?? AuthAccountModel.empty();
    if (account.isEmpty) {
      logService.send('auth_skin_save_failed reason=account_missing');
      throw const NotifierFailure(AuthTextsConfig.accountMissing);
    }
    if (skin.sex != account.sex) {
      logService.send('auth_skin_save_failed reason=sex_mismatch');
      throw const NotifierFailure(AuthTextsConfig.skinNotAllowed);
    }
    final AuthAccountModel updated = account.copyWith(skin: skin);
    _accounts[key] = updated;
    logService.send('auth_skin_saved skin=${skin.skinId}');
    return updated;
  }

  String validate({
    required String nickname,
    required String email,
    required String password,
  }) {
    final List<String> errors = [
      fieldService.nicknameError(nickname: nickname),
      fieldService.emailError(email: email),
      fieldService.passwordError(password: password),
      _uniqueness(nickname: nickname, email: email),
    ];
    return errors.firstWhere(
      (String error) {
        return error.isNotEmpty;
      },
      orElse: () {
        return '';
      },
    );
  }

  String _uniqueness({
    required String nickname,
    required String email,
  }) {
    if (_nicknames.contains(fieldService.nicknameService.keyOf(nickname: nickname))) {
      return AuthTextsConfig.nicknameTaken;
    }
    if (_accounts.containsKey(fieldService.keyOf(email: email))) {
      return AuthTextsConfig.emailTaken;
    }
    return '';
  }

  String _newCode() {
    return List<String>.generate(AuthConfig.codeLength, (int index) {
      return random.nextInt(10).toString();
    }).join();
  }

  void _store({
    required AuthAccountModel account,
    required String password,
  }) {
    final String key = fieldService.keyOf(email: account.email);
    _accounts[key] = account;
    _passwords[key] = password;
    _nicknames.add(fieldService.nicknameService.keyOf(nickname: account.nickname));
  }
}
