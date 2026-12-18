import '../../../core/injection/configs/injection_config.dart';
import '../../auth/repositories/auth_account_repository.dart';
import '../cubits/skin_select_save_cubit.dart';

void loadSkinSelectInjections() {
  injection.registerDependency<SkinSelectSaveCubit>(() {
    return SkinSelectSaveCubit(repository: injection.get<AuthAccountRepository>());
  });
}
