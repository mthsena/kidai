import '../../../core/notifier/failures/notifier_failure.dart';

enum CharacterMaterialSlot {
  skin('skin'),
  hair('hair'),
  face('face'),
  eyeWhite('eye_white'),
  iris('iris'),
  pupil('pupil'),
  eyeHighlight('eye_highlight'),
  ink('ink'),
  top('top'),
  topTrim('top_trim'),
  topPrint('top_print'),
  bottom('bottom'),
  bottomDetail('bottom_detail'),
  sock('sock'),
  shoe('shoe'),
  shoeSole('shoe_sole'),
  shoeDetail('shoe_detail'),
  outline('outline');

  final String materialName;

  const CharacterMaterialSlot(this.materialName);

  static CharacterMaterialSlot fromMaterialName(String name) {
    return values.firstWhere(
      (CharacterMaterialSlot slot) {
        return slot.materialName == name;
      },
      orElse: () {
        throw NotifierFailure('character_unknown_material name=$name');
      },
    );
  }
}
