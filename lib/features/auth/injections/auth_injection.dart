import 'dart:math' as math;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/clock/services/clock_service.dart';
import '../../../core/env/configs/env_config.dart';
import '../../../core/injection/configs/injection_config.dart';
import '../../../core/log/services/log_service.dart';
import '../../../game/character/models/character_sex_model.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../configs/auth_config.dart';
import '../cubits/auth_confirm_cubit.dart';
import '../cubits/auth_resend_code_cubit.dart';
import '../cubits/auth_sign_in_cubit.dart';
import '../cubits/auth_sign_up_cubit.dart';
import '../models/auth_account_model.dart';
import '../models/auth_test_account_model.dart';
import '../repositories/auth_account_repository.dart';
import '../services/auth_field_service.dart';
import '../services/auth_nickname_service.dart';
import '../services/auth_password_service.dart';
import '../services/auth_storage_service.dart';
import '../services/auth_vip_service.dart';

void loadAuthInjections() {
  injection.registerSingleton<AuthNicknameService>(() {
    return AuthNicknameService();
  });
  injection.registerSingleton<AuthFieldService>(() {
    return AuthFieldService(nicknameService: injection.get<AuthNicknameService>());
  });
  injection.registerSingleton<AuthPasswordService>(() {
    return AuthPasswordService(random: math.Random.secure());
  });
  injection.registerSingleton<AuthStorageService>(() {
    return AuthStorageService(
      storage: const FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false)),
      logService: injection.get<LogService>(),
    );
  });
  injection.registerSingleton<AuthVipService>(() {
    return AuthVipService();
  });
  injection.registerSingleton<AuthAccountRepository>(() {
    return AuthAccountRepository(
      logService: injection.get<LogService>(),
      fieldService: injection.get<AuthFieldService>(),
      passwordService: injection.get<AuthPasswordService>(),
      storageService: injection.get<AuthStorageService>(),
      vipService: injection.get<AuthVipService>(),
      clockService: injection.get<ClockService>(),
      random: math.Random.secure(),
      testAccounts: EnvConfig.appEnv == EnvMode.stag
          ? [
              AuthTestAccountModel(
                account: AuthAccountModel.created(
                  email: AuthConfig.testBoyEmail,
                  sex: CharacterSex.boy,
                  nickname: AuthConfig.testBoyNickname,
                  skin: CharacterSkin.boy01,
                ),
                password: AuthConfig.testBoyPassword,
              ),
              AuthTestAccountModel(
                account: AuthAccountModel.created(
                  email: AuthConfig.testGirlEmail,
                  sex: CharacterSex.girl,
                  nickname: AuthConfig.testGirlNickname,
                  skin: CharacterSkin.girl02,
                ),
                password: AuthConfig.testGirlPassword,
              ),
            ]
          : const [],
    );
  });
  injection.registerDependency<AuthSignInCubit>(() {
    return AuthSignInCubit(repository: injection.get<AuthAccountRepository>());
  });
  injection.registerDependency<AuthSignUpCubit>(() {
    return AuthSignUpCubit(repository: injection.get<AuthAccountRepository>());
  });
  injection.registerDependency<AuthResendCodeCubit>(() {
    return AuthResendCodeCubit(repository: injection.get<AuthAccountRepository>());
  });
  injection.registerDependency<AuthConfirmCubit>(() {
    return AuthConfirmCubit(repository: injection.get<AuthAccountRepository>());
  });
}
