enum CharacterBody {
  male('kid_male'),
  female('kid_female');

  final String modelId;

  const CharacterBody(this.modelId);

  String get assetPath {
    return 'assets/characters/$modelId.glb';
  }
}
