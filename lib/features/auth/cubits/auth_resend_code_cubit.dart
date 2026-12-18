import '../../../core/notifier/cubits/notifier_cubit.dart';
import '../models/auth_pending_model.dart';
import '../repositories/auth_account_repository.dart';

class AuthResendCodeCubit extends NotifierCubit<AuthPendingModel> {
  final AuthAccountRepository repository;

  AuthResendCodeCubit({
    required this.repository,
  }) : super(AuthPendingModel.empty());

  Future<void> resend({
    required String email,
  }) async {
    await notify(() {
      return repository.resendCode(email: email);
    });
  }
}
