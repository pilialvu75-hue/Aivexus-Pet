import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Luffy reuses the native preset catalog without renumbering existing pets', () {
    expect(AvatarKind.wolf.index,3);
    expect(AvatarKind.miku.index,32);
    expect(AvatarKind.luffy.index,33);
    final frames=spritePresetFrames[33-30];
    expect(frames.toSet(),hasLength(22));
    expect(spritePresetMoves[33-30][1].toSet(),hasLength(4));
    expect(luffySceneFrames,hasLength(3));
    for(final scene in luffySceneFrames){
      expect(scene,hasLength(15));
      expect(scene.first,0);
      expect(scene.last,0);
      expect(scene.toSet().length,greaterThanOrEqualTo(5));
      expect(scene.every((i)=>i>=0 && i<frames.length),isTrue);
    }
    expect(luffySceneFrames[0],contains(7));
    expect(luffySceneFrames[1],contains(10));
    expect(luffySceneFrames[2],contains(11));
  });
  testWidgets('Luffy can be selected in the regular picker and finish a scene', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PetApp());
    await tester.pump(const Duration(milliseconds:100));
    await tester.tap(find.byTooltip('Preset characters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    await tester.scrollUntilVisible(find.text('Luffy (One Piece)'),260);
    await tester.tap(find.text('Luffy (One Piece)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    final pix = find.byWidgetPredicate((w) =>
      w is CustomPaint && w.painter is AvatarPainter &&
        (w.painter as AvatarPainter).avatar.kind==AvatarKind.luffy);
    int? frame() => (tester.widget<CustomPaint>(pix).painter as AvatarPainter).spriteFrame;
    expect(pix,findsOneWidget);
    expect(frame(),isNull);
    await tester.tap(find.text('Luffy scenes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    expect(find.text('Gum-Gum reach'),findsOneWidget);
    expect(find.text('Hat in the wind'),findsOneWidget);
    expect(find.text('Pirate’s prize'),findsOneWidget);
    await tester.tap(find.text('Gum-Gum reach'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:520));
    expect(frame(),isNotNull);
    await tester.pump(const Duration(milliseconds:2000));
    expect(frame(),isNull);
  });
}
