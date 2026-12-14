import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/pet_motion.dart';
import 'package:aivexus_pet/pet_presets.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:aivexus_pet/sprite_preset_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('legacy Wolf ID unchanged and new sprite presets have real frame cycles', () {
    expect(AvatarKind.wolf.index, 3);
    expect(AvatarKind.gorjuss.index, 38);
    for (final (label, kind) in [('lamu', AvatarKind.lamu), ('ataru', AvatarKind.ataru), ('miku', AvatarKind.miku), ('gorjuss', AvatarKind.gorjuss)]) {
      final preset = petPresets.singleWhere((p) => p.id == label);
      expect(PhotoAvatar.fromStorage(preset.avatar.toStorage())?.kind, kind);
      final slot = preset.avatar.spritePresetSlot!;
      if (kind == AvatarKind.gorjuss) {
        expect(slot, gorjussPresetSlot);
        expect(spritePresetMoves[slot][3], containsAllInOrder([16,17,18,19,20,21]));
      }
      expect(spritePresetFrames[slot], hasLength(22));
      expect(spritePresetFrames[slot].every((frame) => frame.length == 4096), isTrue);
      final steps = {for (var phase = 0.0; phase < 1200; phase += 120) spritePresetFrame(slot, PetAction.walk, phase)};
      expect(steps.length, greaterThanOrEqualTo(4));
    }
  });

  testWidgets('the existing preset picker selects and saves each live character', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PetApp());
    await tester.pump(const Duration(milliseconds: 100));
    Finder painterFor(AvatarKind kind) => find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is AvatarPainter &&
        (w.painter as AvatarPainter).avatar.kind == kind,
    );
    for (final (name, kind) in [('Lamù', AvatarKind.lamu), ('Ataru', AvatarKind.ataru), ('Miku', AvatarKind.miku), ('Gorjuss', AvatarKind.gorjuss)]) {
      await tester.tap(find.byTooltip('Preset characters'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(PresetPicker), findsOneWidget);
      await tester.scrollUntilVisible(find.text(name), 260);
      await tester.tap(find.text(name));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(PresetPicker), findsNothing);
      expect(painterFor(kind), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(PhotoAvatar.fromStorage(prefs.getStringList('pet.avatar.colors'))?.kind, kind);
    }
    await tester.tap(find.byTooltip('Restore sheep'));
    await tester.pump();
    expect(painterFor(AvatarKind.gorjuss), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('pet.avatar.colors'), isFalse);
  });
}
