import 'package:three_js/three_js.dart' as three;

class CharacterLoadedModel {
  final three.Object3D scene;
  final List<three.AnimationClip> clips;

  const CharacterLoadedModel({
    required this.scene,
    required this.clips,
  });

  factory CharacterLoadedModel.empty() {
    return CharacterLoadedModel(scene: three.Object3D(), clips: const []);
  }

  bool get isEmpty {
    return clips.isEmpty && scene.children.isEmpty;
  }
}
