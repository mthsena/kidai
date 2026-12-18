import '../../../core/notifier/cubits/notifier_cubit.dart';
import '../../../game/character/models/character_skin_model.dart';
import '../../auth/models/auth_account_model.dart';
import '../../auth/repositories/auth_account_repository.dart';

class SkinSelectSaveCubit extends NotifierCubit<AuthAccountModel> {
  final AuthAccountRepository repository;

  SkinSelectSaveCubit({
    required this.repository,
  }) : super(AuthAccountModel.empty());

  Future<void> save({
    required String email,
    required CharacterSkin skin,
  }) async {
    await notify(() {
      return repository.saveSkin(email: email, skin: skin);
    });
  }
}
