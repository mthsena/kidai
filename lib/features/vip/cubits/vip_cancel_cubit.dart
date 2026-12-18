import '../../../core/notifier/cubits/notifier_cubit.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/repositories/auth_account_repository.dart';

class VipCancelCubit extends NotifierCubit<AuthAccountModel> {
  final AuthAccountRepository repository;

  VipCancelCubit({
    required this.repository,
  }) : super(AuthAccountModel.empty());

  Future<void> cancel({
    required String email,
  }) async {
    await notify(() {
      return repository.cancelVip(email: email);
    });
  }
}
