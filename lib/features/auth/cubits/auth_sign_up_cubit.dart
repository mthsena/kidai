import '../../../core/notifier/cubits/notifier_cubit.dart';
import '../../../game/character/models/character_sex_model.dart';
import '../models/auth_pending_model.dart';
import '../repositories/auth_account_repository.dart';

class AuthSignUpCubit extends NotifierCubit<AuthPendingModel> {
  final AuthAccountRepository repository;

  AuthSignUpCubit({
    required this.repository,
  }) : super(AuthPendingModel.empty());

  Future<void> signUp({
    required String nickname,
    required String email,
    required String password,
    required CharacterSex sex,
  }) async {
    await notify(() {
      return repository.signUp(nickname: nickname, email: email, password: password, sex: sex);
    });
  }
}
