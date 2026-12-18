import 'package:three_js/three_js.dart' as three;

final class CharacterAnimatorModel {
  final three.AnimationMixer mixer;
  final Map<String, three.AnimationAction> actions;
  three.AnimationAction? current;

  CharacterAnimatorModel({
    required this.mixer,
    required this.actions,
  });

  bool get hasAnimations {
    return actions.isNotEmpty;
  }
}
