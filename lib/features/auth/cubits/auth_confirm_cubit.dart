import '../../../core/notifier/cubits/notifier_cubit.dart';
import '../models/auth_account_model.dart';
import '../repositories/auth_account_repository.dart';

class AuthConfirmCubit extends NotifierCubit<AuthAccountModel> {
  final AuthAccountRepository repository;

  AuthConfirmCubit({
    required this.repository,
  }) : super(AuthAccountModel.empty());

  Future<void> confirm({
    required String email,
    required String code,
  }) async {
    await notify(() {
      return repository.confirm(email: email, code: code);
    });
  }
}
