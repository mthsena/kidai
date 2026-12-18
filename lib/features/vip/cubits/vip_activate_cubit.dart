import '../../../core/notifier/cubits/notifier_cubit.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/repositories/auth_account_repository.dart';

class VipActivateCubit extends NotifierCubit<AuthAccountModel> {
  final AuthAccountRepository repository;

  VipActivateCubit({
    required this.repository,
  }) : super(AuthAccountModel.empty());

  Future<void> activate({
    required String email,
  }) async {
    await notify(() {
      return repository.activateVip(email: email);
    });
  }
}
