import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/pet_presets.dart';
void main(){
 test('all animal kinds have geometry and persist',(){
  expect(animalShapes.length,AvatarKind.values.length-3);
  for(final preset in petPresets.where((p)=>p.avatar.kind.index>=3)){
   expect(PhotoAvatar.fromStorage(preset.avatar.toStorage())?.kind,preset.avatar.kind);
   expect(animalShapes[preset.avatar.kind.index-3],isNotEmpty);
   for(final part in animalShapes[preset.avatar.kind.index-3]){expect(part.length,6);expect(part[4],inInclusiveRange(0,3));}
  }
 });
}
