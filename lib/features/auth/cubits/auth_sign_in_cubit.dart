import '../../../core/notifier/cubits/notifier_cubit.dart';
import '../models/auth_account_model.dart';
import '../repositories/auth_account_repository.dart';

class AuthSignInCubit extends NotifierCubit<AuthAccountModel> {
  final AuthAccountRepository repository;

  AuthSignInCubit({
    required this.repository,
  }) : super(AuthAccountModel.empty());

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await notify(() {
      return repository.signIn(email: email, password: password);
    });
  }
}
