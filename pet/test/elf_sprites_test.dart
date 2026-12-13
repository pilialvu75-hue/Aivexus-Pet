import 'package:aivexus_pet/pet_presets.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('existing Elf and Elfa selections retain their saved IDs', () {
    for (final (id, kind, slot) in [
      ('elfWoman', AvatarKind.elfWoman, 6),
      ('elfMan', AvatarKind.elfMan, 7),
    ]) {
      final preset = petPresets.singleWhere((p) => p.id == id);
      expect(kind.index, slot - 6 + 17);
      final saved = PhotoAvatar.fromStorage(preset.avatar.toStorage())!;
      expect(saved.kind, kind);
      expect(saved.isSpritePreset, isTrue);
      expect(saved.spritePresetSlot, slot);
    }
    expect(AvatarKind.wolf.index, 3);
    expect(AvatarKind.zoro.index, 35);
  });

  test('each elf has distinct gait, airborne poses and a complete skit', () {
    expect(elfSceneFrames.first, 0);
    expect(elfSceneFrames.last, 0);
    for (final slot in [6, 7]) {
      final frames = spritePresetFrames[slot];
      expect(frames, hasLength(22));
      expect(frames.every((f) => f.length == 4096 && f.startsWith('000')), isTrue);
      expect(spritePresetMoves[slot][1].map((i) => frames[i]).toSet(), hasLength(6));
      expect(spritePresetMoves[slot][2].map((i) => frames[i]).toSet(), hasLength(4));
      expect(elfSceneFrames.where((i) => i >= 16).map((i) => frames[i]).toSet(), hasLength(6));
    }
    expect(spritePresetFrames[6][19], isNot(spritePresetFrames[7][19]));
    expect(spritePresetColors[6], isNot(spritePresetColors[7]));
  });
}
