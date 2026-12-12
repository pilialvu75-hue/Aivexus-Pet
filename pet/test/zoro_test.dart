import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Zoro walks, checks his compass and changes direction before returning', () {
    expect(AvatarKind.chopper.index,34);
    expect(AvatarKind.zoro.index,35);
    final slot=AvatarKind.zoro.index-AvatarKind.lamu.index;
    final frames=spritePresetFrames[slot];
    expect(frames,hasLength(22));
    expect(spritePresetMoves[slot][1].map((i)=>frames[i]).toSet().length,6);
    expect(zoroLostTrack.first,zoroLostTrack.last);
    expect(zoroLostTrack.map((row)=>row[0]).toSet().length,greaterThan(8));
    expect(zoroLostTrack.map((row)=>row[1]).toSet().containsAll([16,17,18,19,20,21]),isTrue);
    expect(zoroLostTrack.map((row)=>row[2]).toSet(),{0,1});
    expect(zoroLostTrack.every((row)=>row[0]>=0&&row[0]+96<=192),isTrue);
  });

  testWidgets('Zoro is selectable from the standard Pet picker', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PetApp());
    await tester.pump(const Duration(milliseconds:100));
    await tester.tap(find.byTooltip('Preset characters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    await tester.scrollUntilVisible(find.text('Roronoa Zoro'),260);
    await tester.tap(find.text('Roronoa Zoro'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    expect(find.byWidgetPredicate((w)=>w is CustomPaint && w.painter is AvatarPainter &&
      (w.painter as AvatarPainter).avatar.kind==AvatarKind.zoro),findsOneWidget);
  });
}
