import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Chopper is appended to the sprite protocol and has cotton candy frames', () {
    expect(AvatarKind.luffy.index, 33);
    expect(AvatarKind.chopper.index, 34);
    final slot=AvatarKind.chopper.index-AvatarKind.lamu.index;
    final frames=spritePresetFrames[slot];
    expect(frames,hasLength(22));
    expect(spritePresetMoves[slot][1].map((i)=>frames[i]).toSet().length,greaterThanOrEqualTo(4));
    expect(chopperSceneFrames.first,0);
    expect(chopperSceneFrames.last,0);
    expect(chopperSceneFrames.toSet().containsAll([16,17,18,19,20,21]),isTrue);
  });

  test('Chopper cycles through reindeer and man to full screen and returns to small', () {
    expect(chopperTransformBeats.first, [0,0]);
    expect(chopperTransformBeats.last, [0,0]);
    expect(chopperTransformBeats.map((row)=>row[0]).toSet(), {0,1,2,3});
    expect(chopperTransformBeats.where((row)=>row[0]==3 && row[1]==1000).length,
      greaterThanOrEqualTo(8));
    expect(chopperTransformBeats.indexWhere((row)=>row[0]==1),lessThan(chopperTransformBeats.indexWhere((row)=>row[0]==2)));
    expect(chopperTransformBeats.indexWhere((row)=>row[0]==2),lessThan(chopperTransformBeats.indexWhere((row)=>row[0]==3)));
    expect(chopperTransformBeats.every((row)=>row[1]>=0 && row[1]<=1000), isTrue);
  });

  testWidgets('Chopper is selectable in the same character picker as Luffy', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PetApp());
    await tester.pump(const Duration(milliseconds:100));
    await tester.tap(find.byTooltip('Preset characters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    await tester.scrollUntilVisible(find.text('Tony Tony Chopper'),260);
    await tester.tap(find.text('Tony Tony Chopper'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    expect(find.byWidgetPredicate((w)=>w is CustomPaint && w.painter is AvatarPainter &&
      (w.painter as AvatarPainter).avatar.kind==AvatarKind.chopper),findsOneWidget);
  });
}
