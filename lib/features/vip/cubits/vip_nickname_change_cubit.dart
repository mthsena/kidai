import '../../../core/notifier/cubits/notifier_cubit.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/repositories/auth_account_repository.dart';

class VipNicknameChangeCubit extends NotifierCubit<AuthAccountModel> {
  final AuthAccountRepository repository;

  VipNicknameChangeCubit({
    required this.repository,
  }) : super(AuthAccountModel.empty());

  Future<void> change({
    required String email,
    required String nickname,
  }) async {
    await notify(() {
      return repository.changeNickname(email: email, nickname: nickname);
    });
  }
}
