import '../../../core/injection/configs/injection_config.dart';
import '../../auth/repositories/auth_account_repository.dart';
import '../cubits/vip_activate_cubit.dart';
import '../cubits/vip_cancel_cubit.dart';
import '../cubits/vip_nickname_change_cubit.dart';
import '../services/vip_date_service.dart';

void loadVipInjections() {
  injection.registerSingleton<VipDateService>(() {
    return VipDateService();
  });
  injection.registerDependency<VipActivateCubit>(() {
    return VipActivateCubit(repository: injection.get<AuthAccountRepository>());
  });
  injection.registerDependency<VipCancelCubit>(() {
    return VipCancelCubit(repository: injection.get<AuthAccountRepository>());
  });
  injection.registerDependency<VipNicknameChangeCubit>(() {
    return VipNicknameChangeCubit(repository: injection.get<AuthAccountRepository>());
  });
}
