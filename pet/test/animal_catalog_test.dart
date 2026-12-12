import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/pet_presets.dart';

void main() {
  test('legacy procedural animal kinds retain their geometry and storage IDs', () {
    expect(AvatarKind.lamu.index, 30);
    expect(animalShapes.length, 27);
    for (final preset in petPresets.where((p) => p.avatar.kind.index >= 3 && !p.avatar.isSpritePreset)) {
      final kind = preset.avatar.kind;
      expect(PhotoAvatar.fromStorage(preset.avatar.toStorage())?.kind, kind);
      expect(animalShapes[kind.index - 3], isNotEmpty);
      for (final part in animalShapes[kind.index - 3]) {
        expect(part.length, 6);
        expect(part[4], inInclusiveRange(0, 3));
      }
    }
  });
}
