import 'dart:math' as math;

import '../../../core/clock/services/clock_service.dart';
import '../../../core/log/services/log_service.dart';
import '../../../core/notifier/failures/notifier_failure.dart';
import '../../../game/character/models/character_sex_model.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../configs/auth_config.dart';
import '../configs/auth_texts_config.dart';
import '../models/auth_account_model.dart';
import '../models/auth_document_model.dart';
import '../models/auth_pending_model.dart';
import '../models/auth_signup_model.dart';
import '../models/auth_stored_account_model.dart';
import '../models/auth_test_account_model.dart';
import '../services/auth_field_service.dart';
import '../services/auth_password_service.dart';
import '../services/auth_storage_service.dart';
import '../services/auth_vip_service.dart';

class AuthAccountRepository {
  final LogService logService;
  final AuthFieldService fieldService;
  final AuthPasswordService passwordService;
  final AuthStorageService storageService;
  final AuthVipService vipService;
  final ClockService clockService;
  final math.Random random;
  final List<AuthTestAccountModel> testAccounts;
  final Map<String, AuthStoredAccountModel> _accounts = {};
  final Map<String, AuthSignUpModel> _pending = {};
  final Set<String> _nicknames = {};
  late final Future<void> _restored = _restore();

  AuthAccountRepository({
    required this.logService,
    required this.fieldService,
    required this.passwordService,
    required this.storageService,
    required this.vipService,
    required this.clockService,
    required this.random,
    required this.testAccounts,
  });

  Future<void> _restore() async {
    final List<AuthStoredAccountModel> stored = await storageService.readAccounts();
    for (final AuthStoredAccountModel entry in stored) {
      _remember(stored: entry);
    }
    for (final AuthTestAccountModel test in testAccounts) {
      if (_accounts.containsKey(fieldService.keyOf(email: test.account.email))) {
        continue;
      }
      final String salt = passwordService.newSalt();
      _remember(
        stored: AuthStoredAccountModel(
          account: test.account,
          salt: salt,
          hash: passwordService.hash(password: test.password, salt: salt),
        ),
      );
    }
    logService.send('auth_accounts_restored stored=${stored.length} total=${_accounts.length}');
  }

  Future<AuthAccountModel> signIn({
    required String email,
    required String password,
  }) async {
    await _restored;
    final AuthStoredAccountModel stored = _storedOf(email: email);
    if (stored.isEmpty || !passwordService.matches(password: password, salt: stored.salt, hash: stored.hash)) {
      logService.send('auth_sign_in_failed reason=invalid_credentials');
      throw const NotifierFailure(AuthTextsConfig.invalidCredentials);
    }
    logService.send('auth_sign_in_succeeded sex=${stored.account.sex.name}');
    return _refreshed(stored: stored);
  }

  Future<AuthPendingModel> signUp({
    required Set<AuthDocument> accepted,
    required String nickname,
    required String email,
    required String password,
    required CharacterSex sex,
  }) async {
    if (!accepted.containsAll(AuthDocument.values)) {
      throw const NotifierFailure(AuthTextsConfig.documentsRequired);
    }
    await _restored;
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
    await _restored;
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
    await _restored;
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
    final AuthAccountModel account = AuthAccountModel.created(
      email: pending.email,
      sex: pending.sex,
      nickname: pending.nickname,
      skin: CharacterSkin.firstFree(sex: pending.sex),
    );
    final String salt = passwordService.newSalt();
    _remember(
      stored: AuthStoredAccountModel(
        account: account,
        salt: salt,
        hash: passwordService.hash(password: pending.password, salt: salt),
      ),
    );
    _pending.remove(key);
    await _save();
    logService.send('auth_sign_up_succeeded sex=${account.sex.name}');
    return account;
  }

  Future<AuthAccountModel> saveSkin({
    required String email,
    required CharacterSkin skin,
  }) async {
    await _restored;
    final AuthAccountModel account = await _current(email: email);
    if (skin.sex != account.sex) {
      logService.send('auth_skin_save_failed reason=sex_mismatch');
      throw const NotifierFailure(AuthTextsConfig.skinNotAllowed);
    }
    if (!vipService.canUse(account: account, skin: skin, now: clockService.now())) {
      logService.send('auth_skin_save_failed reason=vip_required');
      throw const NotifierFailure(AuthTextsConfig.skinVipRequired);
    }
    final AuthAccountModel updated = account.withSkin(skin: skin);
    await _update(account: updated);
    logService.send('auth_skin_saved skin=${skin.skinId}');
    return updated;
  }

  Future<AuthAccountModel> saveMood({
    required String email,
    required List<String> moods,
    required int moodTone,
  }) async {
    final AuthAccountModel account = await _current(email: email);
    final AuthAccountModel updated = account.withMoods(moods: moods, moodTone: moodTone);
    await _update(account: updated);
    logService.send('auth_mood_saved moods=${moods.length} tone=$moodTone');
    return updated;
  }

  Future<AuthAccountModel> activateVip({
    required String email,
  }) async {
    final AuthAccountModel account = await _current(email: email);
    final AuthAccountModel updated = vipService.activate(account: account, now: clockService.now());
    await _update(account: updated);
    logService.send('auth_vip_activated');
    return updated;
  }

  Future<AuthAccountModel> cancelVip({
    required String email,
  }) async {
    final AuthAccountModel account = await _current(email: email);
    if (!vipService.isActive(account: account, now: clockService.now())) {
      logService.send('auth_vip_cancel_failed reason=inactive');
      throw const NotifierFailure(AuthTextsConfig.vipRequired);
    }
    final AuthAccountModel updated = vipService.cancel(account: account);
    await _update(account: updated);
    logService.send('auth_vip_canceled');
    return updated;
  }

  Future<AuthAccountModel> changeNickname({
    required String email,
    required String nickname,
  }) async {
    final AuthAccountModel account = await _current(email: email);
    final DateTime now = clockService.now();
    if (!vipService.isActive(account: account, now: now)) {
      logService.send('auth_nickname_change_failed reason=vip_required');
      throw const NotifierFailure(AuthTextsConfig.vipRequired);
    }
    if (!vipService.canChangeNickname(account: account, now: now)) {
      logService.send('auth_nickname_change_failed reason=cooldown');
      throw const NotifierFailure(AuthTextsConfig.nicknameCooldown);
    }
    final String trimmed = nickname.trim();
    final String oldKey = fieldService.nicknameService.keyOf(nickname: account.nickname);
    final String newKey = fieldService.nicknameService.keyOf(nickname: trimmed);
    final String formatError = fieldService.nicknameError(nickname: trimmed);
    if (formatError.isNotEmpty) {
      logService.send('auth_nickname_change_failed reason=invalid');
      throw NotifierFailure(formatError);
    }
    if (newKey == oldKey) {
      logService.send('auth_nickname_change_failed reason=same');
      throw const NotifierFailure(AuthTextsConfig.nicknameSame);
    }
    if (_nicknames.contains(newKey)) {
      logService.send('auth_nickname_change_failed reason=taken');
      throw const NotifierFailure(AuthTextsConfig.nicknameTaken);
    }
    final AuthAccountModel updated = account.withNickname(nickname: trimmed, changedAt: now);
    _nicknames.remove(oldKey);
    await _update(account: updated);
    logService.send('auth_nickname_changed');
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

  AuthStoredAccountModel _storedOf({
    required String email,
  }) {
    return _accounts[fieldService.keyOf(email: email)] ?? AuthStoredAccountModel.empty();
  }

  void _remember({
    required AuthStoredAccountModel stored,
  }) {
    _accounts[fieldService.keyOf(email: stored.account.email)] = stored;
    _nicknames.add(fieldService.nicknameService.keyOf(nickname: stored.account.nickname));
  }

  Future<AuthAccountModel> _current({
    required String email,
  }) async {
    await _restored;
    final AuthStoredAccountModel stored = _storedOf(email: email);
    if (stored.isEmpty) {
      logService.send('auth_account_missing');
      throw const NotifierFailure(AuthTextsConfig.accountMissing);
    }
    return _refreshed(stored: stored);
  }

  Future<AuthAccountModel> _refreshed({
    required AuthStoredAccountModel stored,
  }) async {
    final AuthAccountModel refreshed = vipService.refresh(account: stored.account, now: clockService.now());
    if (refreshed.vipUntil != stored.account.vipUntil || refreshed.skin != stored.account.skin) {
      await _update(account: refreshed);
    }
    return refreshed;
  }

  Future<void> _update({
    required AuthAccountModel account,
  }) async {
    final AuthStoredAccountModel stored = _storedOf(email: account.email);
    _remember(stored: stored.copyWith(account: account));
    await _save();
  }

  Future<void> _save() async {
    await storageService.writeAccounts(accounts: _accounts.values.toList());
  }
}
